final _polaTanggal = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final _polaJam = RegExp(r'^([01]\d|2[0-3])\.[0-5]\d$');

/// Pesan kesalahan per field; kosong berarti slot valid.
Map<String, String> validasiSlot(Map<String, dynamic> slot) {
  final salah = _wajibDiisi(slot, ['dosen', 'lokasi']);
  if (!_tanggalSah(slot['tanggal'])) salah['tanggal'] = 'Format YYYY-MM-DD';
  for (final field in ['jamMulai', 'jamSelesai']) {
    final nilai = slot[field];
    if (nilai is! String || !_polaJam.hasMatch(nilai)) salah[field] = 'Format HH.mm';
  }
  // HH.mm selalu dua digit, jadi urutan teks sama dengan urutan waktu.
  if (!salah.containsKey('jamMulai') &&
      !salah.containsKey('jamSelesai') &&
      (slot['jamSelesai'] as String).compareTo(slot['jamMulai'] as String) <= 0) {
    salah['jamSelesai'] = 'Harus setelah jam mulai';
  }
  return salah;
}

Map<String, String> validasiBimbingan(Map<String, dynamic> isi) {
  final salah = _wajibDiisi(isi, ['mahasiswa', 'nim', 'topik']);
  if (isi['slotId'] is! int) salah['slotId'] = 'Wajib berupa angka';
  final tautan = isi['tautanDokumen'];
  if (tautan != null && !_tautanSah(tautan)) {
    salah['tautanDokumen'] = 'Harus tautan http atau https';
  }
  return salah;
}

/// Status tujuan dan satu-satunya status asal yang sah (docs/kontrak.md Bagian 2).
const statusAsal = {
  'disetujui': 'diajukan',
  'ditolak': 'diajukan',
  'selesai': 'disetujui',
  'dibatalkan': 'diajukan',
};

/// Field identitas pelaku: pembatalan oleh mahasiswa, perubahan lain oleh dosen.
String fieldPelaku(Object? status) => status == 'dibatalkan' ? 'nim' : 'dosen';

Map<String, String> validasiPerubahan(Map<String, dynamic> isi) {
  final status = isi['status'];
  return {
    if (!statusAsal.containsKey(status))
      'status': 'Pilih disetujui, ditolak, selesai, atau dibatalkan',
    ..._wajibDiisi(isi, [
      fieldPelaku(status),
      if (status == 'ditolak') 'alasanTolak',
      if (status == 'selesai') 'catatan',
    ]),
    if (status == 'selesai' && !_daftarTeksSah(isi['tindakLanjut']))
      'tindakLanjut': 'Daftar teks tidak boleh kosong',
  };
}

/// Mencentang satu butir; pelakunya `nim` (mahasiswa) dan/atau `dosen`, minimal satu.
Map<String, String> validasiCentang(Map<String, dynamic> isi) {
  final butir = isi['butir'];
  final pelaku = [
    for (final field in ['nim', 'dosen'])
      if (isi.containsKey(field)) field,
  ];
  return {
    if (butir is! int || butir < 0) 'butir': 'Wajib berupa angka mulai 0',
    if (isi['selesai'] is! bool) 'selesai': 'Wajib true atau false',
    if (pelaku.isEmpty) 'nim': 'Isi nim atau dosen',
    ..._wajibDiisi(isi, pelaku),
  };
}

bool _daftarTeksSah(Object? nilai) =>
    nilai == null || nilai is List && nilai.every((t) => t is String && t.trim().isNotEmpty);

Map<String, String> _wajibDiisi(Map<String, dynamic> isi, List<String> daftarField) => {
  for (final field in daftarField)
    if (isi[field] case final nilai when nilai is! String || nilai.trim().isEmpty)
      field: 'Wajib diisi',
};

/// Skema dibatasi agar aplikasi tidak membuka tautan `javascript:` atau `file:`.
bool _tautanSah(Object nilai) {
  if (nilai is! String) return false;
  if (nilai.trim().isEmpty) return true;
  final uri = Uri.tryParse(nilai.trim());
  return uri != null && (uri.isScheme('http') || uri.isScheme('https')) && uri.host.isNotEmpty;
}

bool _tanggalSah(Object? nilai) {
  if (nilai is! String || !_polaTanggal.hasMatch(nilai)) return false;
  // DateTime menggeser 30 Februari ke Maret, jadi hasilnya dicocokkan lagi.
  return DateTime.tryParse(nilai)?.toIso8601String().startsWith(nilai) ?? false;
}
