import 'package:bimbingan_ku/app/tema.dart';
import 'package:material_ui/material_ui.dart';

// TODO(B): tambahkan inisialisasi Pengaturan, layanan notifikasi, dan MultiProvider
// (SlotStore, BimbinganStore) seperti di main.dart Temuin. Ganti `home` dengan HalamanUtama.
void main() {
  runApp(const BimbinganKuApp());
}

class BimbinganKuApp extends StatelessWidget {
  const BimbinganKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BimbinganKu',
      debugShowCheckedModeBanner: false,
      theme: buatTema(Brightness.light),
      darkTheme: buatTema(Brightness.dark),
      home: const Scaffold(body: Center(child: Text('BimbinganKu'))),
    );
  }
}
