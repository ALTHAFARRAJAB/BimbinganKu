import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:bimbingan_ku/state/pengaturan.dart';
import 'package:bimbingan_ku/state/slot_store.dart';

class FormAjukanLayar extends StatelessWidget {
  const FormAjukanLayar({super.key});

  @override
  Widget build(BuildContext context) {
    final slotStore = context.watch<SlotStore>();
    final bimbinganStore = context.watch<BimbinganStore>();
    final pengaturan = context.watch<Pengaturan>();

    final kesiapan = bimbinganStore.kesiapanTerakhir(
      pengaturan.namaPengguna,
      'Dr. Rina Amelia',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Bimbingan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (kesiapan != null)
            Card(
              color: const Color(0xFFF3F4F6),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Tindak lanjut pertemuan lalu: ${kesiapan.selesai} dari ${kesiapan.total} selesai',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Slot Tersedia:',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...slotStore.slotTerbuka.map(
            (s) => Card(
              child: ListTile(
                title: Text('${s.tanggal} • ${s.jamMulai}-${s.jamSelesai}'),
                subtitle: Text('${s.dosen} • ${s.lokasi}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
