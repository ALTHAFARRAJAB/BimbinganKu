import 'package:bimbingan_ku/app/format_jadwal.dart';
import 'package:bimbingan_ku/app/tema.dart';
import 'package:bimbingan_ku/data/models/bimbingan.dart';
import 'package:bimbingan_ku/data/services/api_bimbingan.dart';
import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BannerPengajuan extends StatelessWidget {
  const BannerPengajuan({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        liveRegion: true,
        child: const ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          tileColor: Warna.disetujuiLatar,
          textColor: Warna.disetujuiTeks,
          iconColor: Warna.disetujuiTeks,
          leading: Icon(Icons.check_circle_outline),
          title: Text('Pengajuan terkirim'),
        ),
      ),
    );
  }
}

class RingkasanBeranda extends StatelessWidget {
  const RingkasanBeranda({super.key, required this.jadwalAktif, required this.tindakLanjut});

  final int jadwalAktif;
  final int tindakLanjut;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Statistik(label: 'Jadwal aktif', jumlah: jadwalAktif),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Statistik(label: 'Tindak lanjut belum selesai', jumlah: tindakLanjut),
          ),
        ],
      ),
    );
  }
}

class _Statistik extends StatelessWidget {
  const _Statistik({required this.label, required this.jumlah});

  final String label;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: tema.textTheme.labelMedium),
              const Spacer(),
              Text(jumlah.toString().padLeft(2, '0'), style: tema.textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class KartuBimbinganBerikutnya extends StatelessWidget {
  const KartuBimbinganBerikutnya({super.key, required this.bimbingan, this.dosen});

  final Bimbingan? bimbingan;
  final String? dosen;

  @override
  Widget build(BuildContext context) {
    final item = bimbingan;
    if (item == null) return const ListTile(title: Text('Belum ada jadwal bimbingan berikutnya.'));

    final jadwal = item.slot;
    final teks = Theme.of(context).textTheme;
    final status = item.status.name;
    final (warnaTeks, latar) = warnaStatus(status);
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dosen ?? item.topik, style: teks.titleSmall),
            Text(formatJadwal(jadwal.tanggal, jadwal.jamMulai, jadwal.jamSelesai)),
            Text(jadwal.lokasi),
            const SizedBox(height: 6),
            DecoratedBox(
              decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Text(
                  '${status[0].toUpperCase()}${status.substring(1)}',
                  style: teks.labelMedium?.copyWith(color: warnaTeks),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KartuTindakLanjut extends StatelessWidget {
  const KartuTindakLanjut({super.key, required this.bimbingan});

  final Bimbingan? bimbingan;

  @override
  Widget build(BuildContext context) {
    final item = bimbingan;
    if (item == null || item.tindakLanjut.isEmpty) {
      return const ListTile(title: Text('Belum ada tindak lanjut dari bimbingan terakhir.'));
    }

    final store = context.watch<BimbinganStore>();
    return Card.outlined(
      child: Column(
        children: [
          for (final (indeks, butir) in item.tindakLanjut.indexed)
            CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(butir.teks),
              value: butir.selesai,
              onChanged: store.menyimpan || store.memuat
                  ? null
                  : (nilai) async {
                      try {
                        await store.centangTindakLanjut(
                          id: item.id,
                          butir: indeks,
                          selesai: nilai!,
                        );
                      } on ApiException catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(e.pesan)));
                        }
                      }
                    },
            ),
        ],
      ),
    );
  }
}
