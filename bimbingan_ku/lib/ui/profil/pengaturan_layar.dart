import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/state/pengaturan.dart';

class PengaturanLayar extends StatelessWidget {
  const PengaturanLayar({super.key});

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<Pengaturan>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Peran Aplikasi (Simulasi)',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SegmentedButton<PeranPengguna>(
            segments: const [
              ButtonSegment(
                value: PeranPengguna.mahasiswa,
                label: Text('Mahasiswa (3 Tab)'),
              ),
              ButtonSegment(
                value: PeranPengguna.dosen,
                label: Text('Dosen (4 Tab)'),
              ),
            ],
            selected: {pengaturan.peran},
            onSelectionChanged: (set) {
              pengaturan.ubahPeran(set.first);
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Nama Pengguna Aktif'),
              subtitle: Text(pengaturan.namaPengguna),
            ),
          ),
          SwitchListTile(
            title: const Text('Notifikasi status bimbingan'),
            value: pengaturan.notifikasiStatus,
            onChanged: pengaturan.setNotifikasiStatus,
          ),
          SwitchListTile(
            title: const Text('Pengingat jadwal H-1'),
            value: pengaturan.pengingatJadwal,
            onChanged: pengaturan.setPengingatJadwal,
          ),
        ],
      ),
    );
  }
}
