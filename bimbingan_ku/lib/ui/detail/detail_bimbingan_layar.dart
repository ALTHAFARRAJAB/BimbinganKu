import 'package:flutter/material.dart';

import 'package:bimbingan_ku/data/models/bimbingan.dart';
import 'package:bimbingan_ku/ui/widgets/chip_status.dart';

class DetailBimbinganLayar extends StatelessWidget {
  final Bimbingan bimbingan;

  const DetailBimbinganLayar({super.key, required this.bimbingan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Bimbingan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              ChipStatus(status: bimbingan.status),
            ],
          ),
          const SizedBox(height: 12),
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
                  Text('Dosen: ${bimbingan.dosen}'),
                  const SizedBox(height: 6),
                  Text('Jadwal: ${bimbingan.tanggal} (${bimbingan.jam})'),
                  const SizedBox(height: 6),
                  Text('Lokasi: ${bimbingan.lokasi}'),
                  if (bimbingan.alasanTolak != null) ...[
                    const Divider(height: 24),
                    Text(
                      'Alasan penolakan: ${bimbingan.alasanTolak}',
                      style: const TextStyle(color: Color(0xFF991B1B)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
