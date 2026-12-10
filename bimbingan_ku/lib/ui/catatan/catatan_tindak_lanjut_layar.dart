import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/state/bimbingan_store.dart';

class CatatanTindakLanjutLayar extends StatelessWidget {
  final int bimbinganId;

  const CatatanTindakLanjutLayar({super.key, required this.bimbinganId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<BimbinganStore>();
    final bimbingan =
        store.daftarBimbingan.firstWhere((b) => b.id == bimbinganId);

    final selesaiCount =
        bimbingan.tindakLanjut.where((tl) => tl.selesai).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan & Tindak Lanjut')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            bimbingan.topik,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CATATAN DOSEN',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(bimbingan.catatan ?? 'Tidak ada catatan.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tindak Lanjut ($selesaiCount dari ${bimbingan.tindakLanjut.length} selesai)',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...List.generate(bimbingan.tindakLanjut.length, (i) {
            final item = bimbingan.tindakLanjut[i];
            return CheckboxListTile(
              value: item.selesai,
              title: Text(item.teks),
              onChanged: (_) => store.toggleTindakLanjut(bimbinganId, i),
            );
          }),
        ],
      ),
    );
  }
}
