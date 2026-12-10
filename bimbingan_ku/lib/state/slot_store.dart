import 'package:flutter/foundation.dart';

import 'package:bimbingan_ku/data/models/slot.dart';
import 'package:bimbingan_ku/data/services/api_exception.dart';
import 'package:bimbingan_ku/data/services/slot_service.dart';

class SlotStore extends ChangeNotifier {
  final SlotService _service;

  SlotStore({required SlotService service}) : _service = service;

  List<Slot> _daftarSlot = [];
  bool _sedangMemuat = false;
  String? _pesanError;

  List<Slot> get daftarSlot => List.unmodifiable(_daftarSlot);
  List<Slot> get slotTerbuka =>
      _daftarSlot.where((s) => !s.terisi).toList(growable: false);
  bool get sedangMemuat => _sedangMemuat;
  String? get pesanError => _pesanError;

  /// SCRUM-20: Mengisi state awal dengan data contoh untuk pengembangan UI
  void muatDataContoh() {
    _daftarSlot = const [
      Slot(
        id: 1,
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Kamis, 17 Des 2026',
        jamMulai: '10.00',
        jamSelesai: '11.00',
        lokasi: 'Ruang Dosen IS-204',
        terisi: false,
      ),
      Slot(
        id: 2,
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Jumat, 18 Des 2026',
        jamMulai: '13.00',
        jamSelesai: '14.00',
        lokasi: 'Online (Google Meet)',
        terisi: false,
      ),
      Slot(
        id: 3,
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Senin, 21 Des 2026',
        jamMulai: '10.00',
        jamSelesai: '11.00',
        lokasi: 'Ruang Dosen IS-204',
        terisi: true,
      ),
    ];
    _pesanError = null;
    notifyListeners();
  }

  /// SCRUM-23: Memuat data slot dari REST API Dart Shelf
  Future<void> muatSlot({String? dosen, bool? terbuka}) async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    try {
      _daftarSlot = await _service.ambilSlot(dosen: dosen, terbuka: terbuka);
    } on ApiException catch (e) {
      _pesanError = e.pesan;
    } catch (_) {
      _pesanError = 'Terjadi kesalahan saat memuat daftar slot.';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  Future<bool> tambahSlot(Map<String, dynamic> payload) async {
    _pesanError = null;
    try {
      final baru = await _service.bukaSlot(payload);
      _daftarSlot = [..._daftarSlot, baru];
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _pesanError = e.pesan;
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusSlot(int id) async {
    _pesanError = null;
    try {
      await _service.hapusSlot(id);
      _daftarSlot = _daftarSlot.where((s) => s.id != id).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _pesanError = e.pesan;
      notifyListeners();
      return false;
    }
  }
}
