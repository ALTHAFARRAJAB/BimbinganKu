import 'package:flutter/foundation.dart';

import 'package:bimbingan_ku/data/models/bimbingan.dart';
import 'package:bimbingan_ku/data/models/tindak_lanjut.dart';
import 'package:bimbingan_ku/data/services/api_exception.dart';
import 'package:bimbingan_ku/data/services/bimbingan_service.dart';

class BimbinganStore extends ChangeNotifier {
  final BimbinganService _service;

  BimbinganStore({required BimbinganService service}) : _service = service;

  List<Bimbingan> _daftarBimbingan = [];
  bool _sedangMemuat = false;
  String? _pesanError;

  List<Bimbingan> get daftarBimbingan => List.unmodifiable(_daftarBimbingan);
  bool get sedangMemuat => _sedangMemuat;
  String? get pesanError => _pesanError;

  /// SCRUM-21: Mengambil informasi kesiapan terbaru dari bimbingan terakhir yang selesai
  InfoKesiapan? kesiapanTerakhir(String mahasiswa, String dosen) {
    final selesaiList = _daftarBimbingan
        .where(
          (b) =>
              b.mahasiswa == mahasiswa &&
              b.dosen == dosen &&
              b.status == 'selesai' &&
              b.tindakLanjut.isNotEmpty,
        )
        .toList();

    if (selesaiList.isEmpty) return null;

    final terakhir = selesaiList.first;
    final jumlahSelesai =
        terakhir.tindakLanjut.where((tl) => tl.selesai).length;
    return InfoKesiapan(
      selesai: jumlahSelesai,
      total: terakhir.tindakLanjut.length,
      dariBimbinganId: terakhir.id,
    );
  }

  /// SCRUM-21: Mengisi state awal dengan data contoh lengkap (semua status + kesiapan)
  void muatDataContoh() {
    _daftarBimbingan = [
      const Bimbingan(
        id: 5,
        slotId: 3,
        mahasiswa: 'Arthur Budi Maharesi',
        nim: '102022300304',
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Senin, 21 Des 2026',
        jam: '10.00–11.00 WIB',
        lokasi: 'Ruang Dosen IS-204',
        topik: 'Bimbingan 05 • Bab 4 Hasil dan Pembahasan',
        tautanDokumen: 'https://drive.google.com/contoh-bab4',
        status: 'disetujui',
        kesiapan: InfoKesiapan(selesai: 1, total: 3, dariBimbinganId: 3),
      ),
      const Bimbingan(
        id: 4,
        slotId: 1,
        mahasiswa: 'Arthur Budi Maharesi',
        nim: '102022300304',
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Kamis, 17 Des 2026',
        jam: '10.00–11.00 WIB',
        lokasi: 'Ruang Dosen IS-204',
        topik: 'Bimbingan 04 • Revisi Bab 3 Metodologi',
        tautanDokumen: 'https://drive.google.com/contoh-bab3',
        status: 'diajukan',
        kesiapan: InfoKesiapan(selesai: 1, total: 3, dariBimbinganId: 3),
      ),
      const Bimbingan(
        id: 3,
        slotId: 10,
        mahasiswa: 'Arthur Budi Maharesi',
        nim: '102022300304',
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Rabu, 02 Des 2026',
        jam: '10.00–11.00 WIB',
        lokasi: 'Ruang Dosen IS-204',
        topik: 'Bimbingan 03 • Metodologi Penelitian',
        tautanDokumen: 'https://drive.google.com/contoh-metodologi',
        status: 'selesai',
        catatan:
            'Perbaiki metodologi penelitian, tambahkan minimal 3 referensi terbaru, dan sesuaikan format penulisan.',
        tindakLanjut: [
          TindakLanjut(teks: 'Revisi subbab metodologi', selesai: true),
          TindakLanjut(
            teks: 'Tambahkan minimal 3 referensi terbaru',
            selesai: false,
          ),
          TindakLanjut(teks: 'Perbaiki format penulisan', selesai: false),
        ],
      ),
      const Bimbingan(
        id: 2,
        slotId: 9,
        mahasiswa: 'Arthur Budi Maharesi',
        nim: '102022300304',
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Rabu, 25 Nov 2026',
        jam: '13.00–14.00 WIB',
        lokasi: 'Online (Google Meet)',
        topik: 'Bimbingan 02 • Tinjauan Pustaka Bab 2',
        status: 'selesai',
        catatan: 'Lanjutkan penyusunan kerangka pemikiran di Bab 3.',
        tindakLanjut: [
          TindakLanjut(teks: 'Lengkapi tabel pembanding jurnal', selesai: true),
        ],
      ),
      const Bimbingan(
        id: 1,
        slotId: 8,
        mahasiswa: 'Arthur Budi Maharesi',
        nim: '102022300304',
        dosen: 'Dr. Rina Amelia',
        tanggal: 'Senin, 16 Nov 2026',
        jam: '10.00–11.00 WIB',
        lokasi: 'Ruang Dosen IS-204',
        topik: 'Bimbingan 01 • Pengajuan Judul Skripsi',
        status: 'ditolak',
        alasanTolak:
            'Jadwal bentrok dengan rapat jurusan. Silakan ajukan slot lain.',
      ),
    ];
    _pesanError = null;
    notifyListeners();
  }

  /// SCRUM-23: Integrasi ke HTTP Service nyata
  Future<void> muatBimbingan({
    String? mahasiswa,
    String? dosen,
    String? status,
  }) async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    try {
      _daftarBimbingan = await _service.ambilBimbingan(
        mahasiswa: mahasiswa,
        dosen: dosen,
        status: status,
      );
    } on ApiException catch (e) {
      _pesanError = e.pesan;
    } catch (_) {
      _pesanError = 'Gagal memuat data bimbingan dari server.';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Simulasi keadaan memuat & error untuk menguji varian UI 04a & 04b tanpa server
  Future<void> simulasiMuatUlang({bool paksaError = false}) async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    if (paksaError) {
      _sedangMemuat = false;
      _pesanError = 'Gagal memuat riwayat bimbingan. Periksa koneksi Anda.';
      notifyListeners();
      return;
    }

    _sedangMemuat = false;
    if (_daftarBimbingan.isEmpty) {
      muatDataContoh();
    } else {
      notifyListeners();
    }
  }

  void kosongkanUntukUji() {
    _daftarBimbingan = [];
    _pesanError = null;
    _sedangMemuat = false;
    notifyListeners();
  }

  void toggleTindakLanjut(int bimbinganId, int indeksTindakLanjut) {
    final idx = _daftarBimbingan.indexWhere((b) => b.id == bimbinganId);
    if (idx == -1) return;

    final item = _daftarBimbingan[idx];
    final daftarBaru = List<TindakLanjut>.from(item.tindakLanjut);
    final target = daftarBaru[indeksTindakLanjut];
    daftarBaru[indeksTindakLanjut] = target.copyWith(selesai: !target.selesai);

    _daftarBimbingan[idx] = item.copyWith(tindakLanjut: daftarBaru);
    notifyListeners();
  }
}
