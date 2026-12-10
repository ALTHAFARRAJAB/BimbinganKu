import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/state/pengaturan.dart';
import 'package:bimbingan_ku/ui/beranda/beranda_mahasiswa_layar.dart';
import 'package:bimbingan_ku/ui/dosen/beranda_dosen_layar.dart';
import 'package:bimbingan_ku/ui/dosen/kelola_slot_layar.dart';
import 'package:bimbingan_ku/ui/dosen/riwayat_dosen_layar.dart';
import 'package:bimbingan_ku/ui/profil/pengaturan_layar.dart';
import 'package:bimbingan_ku/ui/riwayat/riwayat_bimbingan_layar.dart';

class KerangkaNavigasi extends StatefulWidget {
  const KerangkaNavigasi({super.key});

  @override
  State<KerangkaNavigasi> createState() => _KerangkaNavigasiState();
}

class _KerangkaNavigasiState extends State<KerangkaNavigasi> {
  int _indeksTab = 0;
  PeranPengguna? _peranSebelumnya;

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<Pengaturan>();
    final peran = pengaturan.peran;

    if (_peranSebelumnya != peran) {
      _indeksTab = 0;
      _peranSebelumnya = peran;
    }

    final bool isMahasiswa = peran == PeranPengguna.mahasiswa;

    final List<Widget> halaman = isMahasiswa
        ? const [
            BerandaMahasiswaLayar(),
            RiwayatBimbinganLayar(),
            PengaturanLayar(),
          ]
        : const [
            BerandaDosenLayar(),
            KelolaSlotLayar(),
            RiwayatDosenLayar(),
            PengaturanLayar(),
          ];

    final List<NavigationDestination> destinasi = isMahasiswa
        ? const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Slot Saya',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ];

    return Scaffold(
      body: IndexedStack(
        index: _indeksTab,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (index) {
          setState(() => _indeksTab = index);
        },
        destinations: destinasi,
      ),
    );
  }
}
