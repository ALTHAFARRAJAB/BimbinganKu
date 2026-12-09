import 'package:bimbingan_ku/app/tema.dart';
import 'package:bimbingan_ku/data/services/api_bimbingan.dart';
import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:bimbingan_ku/ui/beranda/beranda_mahasiswa.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const BimbinganKuApp());
}

class BimbinganKuApp extends StatelessWidget {
  const BimbinganKuApp({super.key, this.client});

  final http.Client? client;

  @override
  Widget build(BuildContext context) {
    const alamat = String.fromEnvironment('BIMBINGAN_API_URL');
    const mahasiswa = String.fromEnvironment(
      'BIMBINGAN_MAHASISWA',
      defaultValue: 'Mahasiswa Contoh',
    );
    const nim = String.fromEnvironment('BIMBINGAN_NIM', defaultValue: '0000000000');
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';

    return ChangeNotifierProvider(
      create: (_) => BimbinganStore(
        ApiBimbingan(Uri.parse(alamat.isEmpty ? 'http://$host:8080' : alamat), client: client),
        mahasiswa: mahasiswa,
        nim: nim,
      )..muat(),
      child: MaterialApp(
        title: 'BimbinganKu',
        debugShowCheckedModeBanner: false,
        theme: buatTema(Brightness.light),
        darkTheme: buatTema(Brightness.dark),
        home: const BerandaMahasiswa(),
      ),
    );
  }
}
