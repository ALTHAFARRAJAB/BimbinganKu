import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

/// Membuat respons JSON dengan kode status tertentu.
Response json(Object? isi, {int status = 200}) => Response(
  status,
  body: jsonEncode(isi),
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Router buatRouter() {
  final app = Router();

  app.get('/', (Request req) => json({'pesan': 'BimbinganKu API berjalan', 'versi': '0.1'}));

  // TODO(A): tambahkan endpoint /api/slot dan /api/bimbingan sesuai docs/kontrak.md,
  // lengkap dengan validasi, aturan 409 (bentrok / sudah terisi), dan perpindahan status.

  return app;
}

Future<void> main() async {
  final handler = const Pipeline().addMiddleware(logRequests()).addHandler(buatRouter().call);
  final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);
  stdout.writeln('BimbinganKu API berjalan di http://${server.address.host}:${server.port}');
}
