import 'package:material_ui/material_ui.dart';

/// Token warna dari design system Figma BimbinganKu. Pemilik: anggota E.
class Warna {
  static const merahUtama = Color(0xFFE4002B); // tombol utama, aksen
  static const merahTua = Color(0xFFA6192E); // tombol ditekan
  static const abuTua = Color(0xFF55565B); // teks isi
  // Di Figma abu redup bernilai #959597 (kontras 2,99:1 di putih). Dipakai #6B6C70 (5,24:1)
  // agar teks kecil lolos kontras 4,5:1.
  static const abuRedup = Color(0xFF6B6C70);
  static const latar = Color(0xFFF7F7F8);
  static const garis = Color(0xFFE7E7EA);

  // Status bimbingan. Warna latar adalah perkiraan dari Figma, sesuaikan jika perlu.
  static const diajukanTeks = Color(0xFF8A5C00);
  static const diajukanLatar = Color(0xFFFFF1CC);
  static const disetujuiTeks = Color(0xFF187A43);
  static const disetujuiLatar = Color(0xFFE8F5EC);
  static const ditolakTeks = Color(0xFFB42318);
  static const ditolakLatar = Color(0xFFFDE8E6);
  static const selesaiTeks = Color(0xFF55565B);
  static const selesaiLatar = Color(0xFFEEEEF0);
}

/// Pasangan warna (teks, latar) untuk chip status bimbingan.
(Color, Color) warnaStatus(String status) => switch (status) {
  'diajukan' => (Warna.diajukanTeks, Warna.diajukanLatar),
  'disetujui' => (Warna.disetujuiTeks, Warna.disetujuiLatar),
  'ditolak' || 'dibatalkan' => (Warna.ditolakTeks, Warna.ditolakLatar),
  _ => (Warna.selesaiTeks, Warna.selesaiLatar),
};

ThemeData buatTema(Brightness kecerahan) {
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.merahUtama,
    brightness: kecerahan,
  ).copyWith(primary: Warna.merahUtama, onPrimary: Colors.white, error: Warna.ditolakTeks);
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: kecerahan == Brightness.light ? Warna.latar : null,
  );
}
