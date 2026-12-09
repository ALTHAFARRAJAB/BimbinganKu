import 'dart:convert';

import 'package:shelf/shelf.dart';

/// Isi permintaan sebagai objek JSON, atau null jika bukan.
Future<Map<String, dynamic>?> bacaObjek(Request req) async {
  try {
    final isi = jsonDecode(await req.readAsString());
    return isi is Map<String, dynamic> ? isi : null;
  } on FormatException {
    return null;
  }
}
