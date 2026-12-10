import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:bimbingan_ku/data/models/bimbingan.dart';
import 'package:bimbingan_ku/data/services/api_exception.dart';

class BimbinganService {
  final String baseUrl;
  final http.Client _client;

  BimbinganService({
    required this.baseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Future<dynamic> _minta(
    String metode,
    String path, {
    Map<String, String>? queryParams,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: queryParams);
    final headers = {'Content-Type': 'application/json'};

    late http.Response response;
    try {
      switch (metode) {
        case 'GET':
          response = await _client.get(uri, headers: headers);
          break;
        case 'POST':
          response = await _client.post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case 'PATCH':
          response = await _client.patch(
            uri,
            headers: headers,
            body: jsonEncode(body),
          );
          break;
        case 'DELETE':
          response = await _client.delete(uri, headers: headers);
          break;
        default:
          throw ApiException(statusCode: 500, pesan: 'Metode HTTP tidak dikenal');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw const ApiException(
        statusCode: 0,
        pesan: 'Gagal terhubung ke server. Periksa koneksi jaringan Anda.',
      );
    }

    if (response.statusCode == 204 || response.body.isEmpty) {
      return null;
    }

    final Map<String, dynamic> decoded =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded['data'];
    }

    throw ApiException(
      statusCode: response.statusCode,
      pesan: decoded['error']?.toString() ?? 'Terjadi kesalahan pada server',
      detail: decoded['detail'] is Map<String, dynamic>
          ? decoded['detail'] as Map<String, dynamic>
          : null,
    );
  }

  Future<List<Bimbingan>> ambilBimbingan({
    String? mahasiswa,
    String? dosen,
    String? status,
  }) async {
    final query = <String, String>{};
    if (mahasiswa != null && mahasiswa.isNotEmpty) {
      query['mahasiswa'] = mahasiswa;
    }
    if (dosen != null && dosen.isNotEmpty) query['dosen'] = dosen;
    if (status != null && status.isNotEmpty) query['status'] = status;

    final data = await _minta(
      'GET',
      '/api/bimbingan',
      queryParams: query.isEmpty ? null : query,
    );

    final list = data as List<dynamic>? ?? [];
    return list
        .map((e) => Bimbingan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Bimbingan> ajukanBimbingan(Map<String, dynamic> payload) async {
    final data = await _minta('POST', '/api/bimbingan', body: payload);
    return Bimbingan.fromJson(data as Map<String, dynamic>);
  }

  Future<Bimbingan> perbaruiBimbingan(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final data = await _minta('PATCH', '/api/bimbingan/$id', body: payload);
    return Bimbingan.fromJson(data as Map<String, dynamic>);
  }

  Future<void> batalkanBimbingan(int id) async {
    await _minta('DELETE', '/api/bimbingan/$id');
  }
}
