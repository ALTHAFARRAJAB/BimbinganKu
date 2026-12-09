import 'dart:convert';

import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

import '../bin/server.dart';

Future<(int, Map<String, dynamic>)> ambil(String jalur) async {
  final db = bukaPenyimpanan(':memory:', seed: 'data/seed.json');
  addTearDown(db.close);
  final res = await buatRouter(db).call(Request('GET', Uri.parse('http://localhost$jalur')));
  return (res.statusCode, jsonDecode(await res.readAsString()) as Map<String, dynamic>);
}

void main() {
  test('SCRUM-10 GET / merespons 200 dengan bentuk {"data": ...}', () async {
    final (status, isi) = await ambil('/');
    expect(status, 200);
    expect(isi.keys, ['data']);
  });

  test('SCRUM-10 rute tak dikenal merespons 404 dengan bentuk {"error", "detail"}', () async {
    final (status, isi) = await ambil('/tidak-ada');
    expect(status, 404);
    expect(isi, {'error': 'Rute tidak ditemukan', 'detail': <String, dynamic>{}});
  });
}
