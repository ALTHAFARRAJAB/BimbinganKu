import 'package:flutter/material.dart';

import 'package:bimbingan_ku/app/kerangka_navigasi.dart';
import 'package:bimbingan_ku/app/tema.dart';

class Aplikasi extends StatelessWidget {
  const Aplikasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BimbinganKu',
      debugShowCheckedModeBanner: false,
      theme: TemaAplikasi.terang,
      home: const KerangkaNavigasi(),
    );
  }
}
