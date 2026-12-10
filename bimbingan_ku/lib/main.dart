import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/app/aplikasi.dart';
import 'package:bimbingan_ku/data/services/bimbingan_service.dart';
import 'package:bimbingan_ku/data/services/slot_service.dart';
import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:bimbingan_ku/state/pengaturan.dart';
import 'package:bimbingan_ku/state/slot_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Ganti baseUrl sesuai alamat server Dart Shelf Anda
  // Android Emulator: http://10.0.2.2:8080 | Web/Desktop: http://localhost:8080
  const String baseUrl = 'http://10.0.2.2:8080';

  final slotService = SlotService(baseUrl: baseUrl);
  final bimbinganService = BimbinganService(baseUrl: baseUrl);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => Pengaturan()),
        ChangeNotifierProvider(
          create: (_) => SlotStore(service: slotService)..muatDataContoh(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              BimbinganStore(service: bimbinganService)..muatDataContoh(),
        ),
      ],
      child: const Aplikasi(),
    ),
  );
}
