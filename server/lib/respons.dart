import 'dart:convert';

import 'package:shelf/shelf.dart';

/// Bentuk respons di docs/kontrak.md Bagian 3.
Response sukses(Object? data, {int status = 200}) =>
    _json(status, {'data': data, if (data is List) 'total': data.length});

Response gagal(int status, String pesan, {Map<String, String> detail = const {}}) =>
    _json(status, {'error': pesan, 'detail': detail});

Response _json(int status, Object isi) => Response(
  status,
  body: jsonEncode(isi),
  headers: {'content-type': 'application/json; charset=utf-8'},
);
