import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/data/models/bimbingan.dart';
import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:bimbingan_ku/state/pengaturan.dart';
import 'package:bimbingan_ku/ui/catatan/catatan_tindak_lanjut_layar.dart';
import 'package:bimbingan_ku/ui/detail/detail_bimbingan_layar.dart';
import 'package:bimbingan_ku/ui/form/form_ajukan_layar.dart';
import 'package:bimbingan_ku/ui/widgets/chip_status.dart';
import 'package:bimbingan_ku/ui/widgets/keadaan_daftar.dart';

enum FilterRiwayat { semua, berlangsung, selesai }

/// SCRUM-24: Layar 04 Riwayat Bimbingan Mahasiswa + Varian 04a–04e
class RiwayatBimbinganLayar extends StatefulWidget {
  const RiwayatBimbinganLayar({super.key});

  @override
  State<RiwayatBimbinganLayar> createState() => _RiwayatBimbinganLayarState();
}

class _RiwayatBimbinganLayarState extends State<RiwayatBimbinganLayar> {
  FilterRiwayat _filterAktif = FilterRiwayat.semua;

  List<Bimbingan> _terapkanFilter(List<Bimbingan> semua) {
    switch (_filterAktif) {
      case FilterRiwayat.berlangsung:
        // Varian 04d: Filter Berlangsung (diajukan & disetujui)
        return semua
            .where((b) => b.status == 'diajukan' || b.status == 'disetujui')
            .toList();
      case FilterRiwayat.selesai:
        // Varian 04e: Filter Selesai
        return semua.where((b) => b.status == 'selesai').toList();
      case FilterRiwayat.semua:
        return semua;
    }
  }

  void _bukaDetailAtauCatatan(Bimbingan item) {
    if (item.status == 'selesai') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CatatanTindakLanjutLayar(bimbinganId: item.id),
        ),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetailBimbinganLayar(bimbingan: item),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<BimbinganStore>();
    final pengaturan = context.watch<Pengaturan>();

    final daftarMahasiswa = store.daftarBimbingan
        .where((b) => b.mahasiswa == pengaturan.namaPengguna)
        .toList();
    final hasilFilter = _terapkanFilter(daftarMahasiswa);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'BimbinganKu',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
            Text(
              'Riwayat Bimbingan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          // Menu bantu untuk simulasi varian 04a–04c saat demo di VS Code
          PopupMenuButton<String>(
            tooltip: 'Simulasi Varian 04a–04c',
            onSelected: (value) {
              if (value == 'memuat') {
                store.simulasiMuatUlang();
              } else if (value == 'error') {
                store.simulasiMuatUlang(paksaError: true);
              } else if (value == 'kosong') {
                store.kosongkanUntukUji();
              } else if (value == 'reset') {
                store.muatDataContoh();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'memuat',
                child: Text('Simulasi 04a: Memuat'),
              ),
              PopupMenuItem(
                value: 'error',
                child: Text('Simulasi 04b: Error'),
              ),
              PopupMenuItem(
                value: 'kosong',
                child: Text('Simulasi 04c: Kosong'),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Text('Muat Ulang Data Contoh'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterChips(store),
          Expanded(
            child: _buildKontenUtama(store, hasilFilter),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BimbinganStore store) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Semua'),
            selected: _filterAktif == FilterRiwayat.semua,
            onSelected: (_) =>
                setState(() => _filterAktif = FilterRiwayat.semua),
          ),
          ChoiceChip(
            label: const Text('Berlangsung'),
            selected: _filterAktif == FilterRiwayat.berlangsung,
            onSelected: (_) {
              setState(() => _filterAktif = FilterRiwayat.berlangsung);
              store.simulasiMuatUlang();
            },
          ),
          ChoiceChip(
            label: const Text('Selesai'),
            selected: _filterAktif == FilterRiwayat.selesai,
            onSelected: (_) =>
                setState(() => _filterAktif = FilterRiwayat.selesai),
          ),
        ],
      ),
    );
  }

  Widget _buildKontenUtama(BimbinganStore store, List<Bimbingan> hasilFilter) {
    // Varian 04a: Memuat
    if (store.sedangMemuat) {
      return const KeadaanMemuatDaftar();
    }

    // Varian 04b: Error
    if (store.pesanError != null) {
      return KeadaanErrorDaftar(
        pesan: store.pesanError!,
        onCobaLagi: () => store.simulasiMuatUlang(),
      );
    }

    // Varian 04c: Kosong
    if (hasilFilter.isEmpty) {
      return KeadaanKosongDaftar(
        judul: 'Belum ada riwayat bimbingan',
        subjudul:
            'Pengajuan dan riwayat sesi bimbingan Anda akan tampil di sini.',
        labelTombol: 'Ajukan Bimbingan',
        onAksi: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const FormAjukanLayar()),
          );
        },
      );
    }

    // Layar 04 Normal / 04d / 04e
    return RefreshIndicator(
      onRefresh: () => store.simulasiMuatUlang(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: hasilFilter.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = hasilFilter[index];
          return _KartuRiwayatBimbingan(
            bimbingan: item,
            onTap: () => _bukaDetailAtauCatatan(item),
          );
        },
      ),
    );
  }
}

class _KartuRiwayatBimbingan extends StatelessWidget {
  final Bimbingan bimbingan;
  final VoidCallback onTap;

  const _KartuRiwayatBimbingan({
    required this.bimbingan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tlSelesai = bimbingan.tindakLanjut.where((t) => t.selesai).length;
    final tlTotal = bimbingan.tindakLanjut.length;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      bimbingan.topik,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ChipStatus(status: bimbingan.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${bimbingan.tanggal} • ${bimbingan.jam}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF4B5563),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${bimbingan.dosen} • ${bimbingan.lokasi}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                ),
              ),
              if (tlTotal > 0) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Tindak lanjut: $tlSelesai dari $tlTotal selesai',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
