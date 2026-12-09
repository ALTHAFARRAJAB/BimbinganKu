import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:sqlite3/sqlite3.dart';

import '../bin/server.dart';

/// Menjalankan satu permintaan pada router; mengembalikan status dan isi JSON.
Future<(int, dynamic)> kirimKe(Database db, String metode, String jalur, [Object? isi]) async {
  final res = await buatRouter(db).call(
    Request(
      metode,
      Uri.parse('http://localhost$jalur'),
      body: isi is String || isi == null ? isi : jsonEncode(isi),
    ),
  );
  final teks = await res.readAsString();
  return (res.statusCode, teks.isEmpty ? null : jsonDecode(teks) as dynamic);
}
