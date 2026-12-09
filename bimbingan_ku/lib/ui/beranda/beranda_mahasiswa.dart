import 'dart:async';

import 'package:bimbingan_ku/app/format_jadwal.dart';
import 'package:bimbingan_ku/data/models/bimbingan.dart';
import 'package:bimbingan_ku/data/models/status_bimbingan.dart';
import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:bimbingan_ku/ui/beranda/isi_beranda.dart';
import 'package:bimbingan_ku/ui/form/form_ajukan.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BerandaMahasiswa extends StatefulWidget {
  const BerandaMahasiswa({super.key});

  @override
  State<BerandaMahasiswa> createState() => _BerandaMahasiswaState();
}

class _BerandaMahasiswaState extends State<BerandaMahasiswa> {
  final _gulir = ScrollController();
  late final AppLifecycleListener _siklus;
  Timer? _timerBanner;
  bool _tampilkanBanner = false;

  @override
  void initState() {
    super.initState();
    _siklus = AppLifecycleListener(
      onResume: () {
        if (ModalRoute.isCurrentOf(context) == true) context.read<BimbinganStore>().muat();
      },
    );
  }

  Future<void> _bukaForm() async {
    final rute = MaterialPageRoute<bool>(builder: (_) => const FormAjukan());
    final terkirim = await Navigator.of(context).push(rute);
    if (terkirim != true) return;
    await rute.completed;
    if (!mounted) return;

    _timerBanner?.cancel();
    if (_gulir.hasClients) _gulir.jumpTo(0);
    setState(() => _tampilkanBanner = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _timerBanner = Timer(const Duration(seconds: 2), () {
        setState(() => _tampilkanBanner = false);
      });
    });
  }

  @override
  void dispose() {
    _timerBanner?.cancel();
    _siklus.dispose();
    _gulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<BimbinganStore>();
    final terurut = [...store.daftar]..sort(_urutJadwal);
    final aktif = terurut.where(
      (item) => switch (item.status) {
        StatusBimbingan.diajukan || StatusBimbingan.disetujui => true,
        _ => false,
      },
    );
    final sekarang = DateTime.now();
    final berikutnya = aktif.where((item) {
      final jadwal = item.slot;
      return jadwalBelumBerakhir(jadwal.tanggal, jadwal.jamSelesai, sekarang);
    }).firstOrNull;
    final selesai = terurut.reversed.where((item) => item.status == StatusBimbingan.selesai);
    final terakhir = selesai.firstOrNull;
    final tertunda = selesai.expand((item) => item.tindakLanjut).where((item) => !item.selesai);
    final dosen = store.slot.where((item) => item.id == berikutnya?.slotId).firstOrNull?.dosen;
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              child: const Text('BK'),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BimbinganKu', style: teks.labelMedium),
                  Text('Beranda Mahasiswa', style: teks.titleLarge),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: RefreshIndicator(
              onRefresh: store.muat,
              child: ListView(
                controller: _gulir,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  if (_tampilkanBanner) const BannerPengajuan(),
                  Text('Halo, ${store.mahasiswa.split(' ').first}!', style: teks.headlineSmall),
                  const Text('Semangat menyelesaikan tugas akhirmu.'),
                  const SizedBox(height: 16),
                  if (store.memuat && store.daftar.isEmpty)
                    const Center(child: CircularProgressIndicator())
                  else ...[
                    if (store.error case final pesan?)
                      ListTile(
                        title: Text(pesan),
                        trailing: TextButton(onPressed: store.muat, child: const Text('Coba lagi')),
                      ),
                    if (store.error == null || store.daftar.isNotEmpty) ...[
                      RingkasanBeranda(jadwalAktif: aktif.length, tindakLanjut: tertunda.length),
                      const SizedBox(height: 16),
                      Text('Bimbingan berikutnya', style: teks.titleMedium),
                      KartuBimbinganBerikutnya(bimbingan: berikutnya, dosen: dosen),
                      const SizedBox(height: 12),
                      Text('Tindak lanjut terakhir', style: teks.titleMedium),
                      KartuTindakLanjut(bimbingan: terakhir),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: store.memuat || store.menyimpan ? null : _bukaForm,
                        child: const Text('Ajukan Bimbingan'),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

int _urutJadwal(Bimbingan a, Bimbingan b) {
  final tanggal = a.slot.tanggal.compareTo(b.slot.tanggal);
  if (tanggal != 0) return tanggal;
  final jam = a.slot.jamMulai.compareTo(b.slot.jamMulai);
  return jam != 0 ? jam : a.id.compareTo(b.id);
}
