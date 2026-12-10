import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bimbingan_ku/app/aplikasi.dart';
import 'package:bimbingan_ku/data/services/bimbingan_service.dart';
import 'package:bimbingan_ku/data/services/slot_service.dart';
import 'package:bimbingan_ku/state/bimbingan_store.dart';
import 'package:bimbingan_ku/state/pengaturan.dart';
import 'package:bimbingan_ku/state/slot_store.dart';

void main() {
  testWidgets('Aplikasi memuat kerangka navigasi dan tab Riwayat', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => Pengaturan()),
          ChangeNotifierProvider(
            create: (_) =>
                SlotStore(service: SlotService(baseUrl: 'http://localhost:8080'))
                  ..muatDataContoh(),
          ),
          ChangeNotifierProvider(
            create: (_) => BimbinganStore(
              service: BimbinganService(baseUrl: 'http://localhost:8080'),
            )..muatDataContoh(),
          ),
        ],
        child: const Aplikasi(),
      ),
    );

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Bimbingan'), findsOneWidget);
  });
}
