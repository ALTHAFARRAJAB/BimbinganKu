import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:bimbingan_ku/state/pengaturan.dart';
import 'package:bimbingan_ku/ui/form/form_ajukan_layar.dart';
import 'package:bimbingan_ku/ui/widgets/chip_status.dart';

class BerandaMahasiswaLayar extends StatelessWidget {
  const BerandaMahasiswaLayar({super.key});

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<Pengaturan>();
    final store = context.watch<BimbinganStore>();

    final daftar = store.daftarBimbingan
        .where((b) => b.mahasiswa == pengaturan.namaPengguna)
        .toList();
    final aktif = daftar
        .where((b) => b.status == 'diajukan' || b.status == 'disetujui')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Mahasiswa'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Halo, ${pengaturan.namaPengguna.split(' ').first}!',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Semangat menyelesaikan tugas akhirmu.',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 16),
          if (aktif.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Bimbingan berikutnya',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        ChipStatus(status: aktif.first.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(aktif.first.topik),
                    const SizedBox(height: 4),
                    Text(
                      '${aktif.first.tanggal} • ${aktif.first.jam}',
                      style: const TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FormAjukanLayar()),
              );
            },
            child: const Text('Ajukan Bimbingan'),
          ),
        ],
      ),
    );
  }
}
