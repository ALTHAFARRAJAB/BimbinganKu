final _polaTanggal = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final _polaJam = RegExp(r'^([01]\d|2[0-3])\.[0-5]\d$');

/// Pesan kesalahan per field; kosong berarti slot valid.
Map<String, String> validasiSlot(Map<String, dynamic> slot) {
  final salah = <String, String>{};
  for (final field in ['dosen', 'lokasi']) {
    final nilai = slot[field];
    if (nilai is! String || nilai.trim().isEmpty) salah[field] = 'Wajib diisi';
  }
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

bool _tanggalSah(Object? nilai) {
  if (nilai is! String || !_polaTanggal.hasMatch(nilai)) return false;
  // DateTime menggeser 30 Februari ke Maret, jadi hasilnya dicocokkan lagi.
  return DateTime.tryParse(nilai)?.toIso8601String().startsWith(nilai) ?? false;
}
