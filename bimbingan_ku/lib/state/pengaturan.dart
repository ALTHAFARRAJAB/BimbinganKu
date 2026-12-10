import 'package:flutter/foundation.dart';

enum PeranPengguna { mahasiswa, dosen }

class Pengaturan extends ChangeNotifier {
  PeranPengguna _peran = PeranPengguna.mahasiswa;
  String _namaPengguna = 'Arthur Budi Maharesi';
  String _nim = '102022300304';
  bool _notifikasiStatus = true;
  bool _pengingatJadwal = true;

  PeranPengguna get peran => _peran;
  String get namaPengguna => _namaPengguna;
  String get nim => _nim;
  bool get notifikasiStatus => _notifikasiStatus;
  bool get pengingatJadwal => _pengingatJadwal;

  void ubahPeran(PeranPengguna peranBaru) {
    if (_peran == peranBaru) return;
    _peran = peranBaru;
    _namaPengguna = peranBaru == PeranPengguna.mahasiswa
        ? 'Arthur Budi Maharesi'
        : 'Dr. Rina Amelia';
    notifyListeners();
  }

  void ubahNama(String nama) {
    _namaPengguna = nama;
    notifyListeners();
  }

  void ubahNim(String nim) {
    _nim = nim;
    notifyListeners();
  }

  void setNotifikasiStatus(bool aktif) {
    _notifikasiStatus = aktif;
    notifyListeners();
  }

  void setPengingatJadwal(bool aktif) {
    _pengingatJadwal = aktif;
    notifyListeners();
  }
}
