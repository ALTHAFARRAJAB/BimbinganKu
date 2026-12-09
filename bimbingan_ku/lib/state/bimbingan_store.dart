import 'package:bimbingan_ku/data/models/bimbingan.dart';
import 'package:bimbingan_ku/data/models/slot.dart';
import 'package:bimbingan_ku/data/models/status_bimbingan.dart';
import 'package:bimbingan_ku/data/services/api_bimbingan.dart';
import 'package:flutter/foundation.dart';

class BimbinganStore extends ChangeNotifier {
  BimbinganStore(this._api, {required this.mahasiswa, required this.nim});

  final ApiBimbingan _api;
  final String mahasiswa;
  final String nim;

  List<Bimbingan> _daftar = const [];
  List<Slot> _slot = const [];
  bool _memuat = false;
  bool _menyimpan = false;
  bool _disposed = false;
  String? _error;

  List<Bimbingan> get daftar => _daftar;
  List<Slot> get slot => _slot;
  bool get memuat => _memuat;
  bool get menyimpan => _menyimpan;
  String? get error => _error;

  Iterable<Slot> get slotTersedia {
    final slotTerisi = {
      for (final bimbingan in daftar)
        if (bimbingan.status == StatusBimbingan.diajukan ||
            bimbingan.status == StatusBimbingan.disetujui ||
            bimbingan.status == StatusBimbingan.selesai)
          bimbingan.slotId,
    };
    return slot.where((item) => !item.terisi && !slotTerisi.contains(item.id));
  }

  Future<void> muat() async {
    if (_memuat || _menyimpan) return;
    _memuat = true;
    _error = null;
    notifyListeners();
    try {
      final daftar = await _api.daftarBimbingan(mahasiswa);
      _slot = List.unmodifiable(await _api.daftarSlot());
      _daftar = List.unmodifiable(daftar.where((bimbingan) => bimbingan.nim == nim));
    } on ApiException catch (e) {
      _error = e.pesan;
    } finally {
      _memuat = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> ajukan({required int slotId, required String topik, String? tautanDokumen}) =>
      _simpan(
        () => _api.ajukan(
          slotId: slotId,
          mahasiswa: mahasiswa,
          nim: nim,
          topik: topik,
          tautanDokumen: tautanDokumen,
        ),
      );

  Future<void> centangTindakLanjut({required int id, required int butir, required bool selesai}) =>
      _simpan(() => _api.centangTindakLanjut(id: id, nim: nim, butir: butir, selesai: selesai));

  Future<void> _simpan(Future<Bimbingan> Function() kirim) async {
    if (_memuat || _menyimpan) throw const ApiException('Tunggu hingga proses sebelumnya selesai.');
    _menyimpan = true;
    notifyListeners();
    try {
      final hasil = await kirim();
      _daftar = List.unmodifiable([hasil, ..._daftar.where((item) => item.id != hasil.id)]);
    } finally {
      _menyimpan = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _api.tutup();
    super.dispose();
  }
}
