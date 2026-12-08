import 'package:bimbingan_ku/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Aplikasi berjalan dan menampilkan judul', (tester) async {
    await tester.pumpWidget(const BimbinganKuApp());
    expect(find.text('BimbinganKu'), findsOneWidget);
  });
}
