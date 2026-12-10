import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:bimbingan_ku/data/models/slot.dart';
import 'package:bimbingan_ku/data/services/api_exception.dart';

class SlotService {
  final String baseUrl;
  final http.Client _client;

  SlotService({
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
        case 'PUT':
          response = await _client.put(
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

  Future<List<Slot>> ambilSlot({String? dosen, bool? terbuka}) async {
    final query = <String, String>{};
    if (dosen != null && dosen.isNotEmpty) query['dosen'] = dosen;
    if (terbuka != null) query['terbuka'] = terbuka.toString();

    final data = await _minta(
      'GET',
      '/api/slot',
      queryParams: query.isEmpty ? null : query,
    );

    final list = data as List<dynamic>? ?? [];
    return list.map((e) => Slot.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Slot> bukaSlot(Map<String, dynamic> payload) async {
    final data = await _minta('POST', '/api/slot', body: payload);
    return Slot.fromJson(data as Map<String, dynamic>);
  }

  Future<Slot> ubahSlot(int id, Map<String, dynamic> payload) async {
    final data = await _minta('PUT', '/api/slot/$id', body: payload);
    return Slot.fromJson(data as Map<String, dynamic>);
  }

  Future<void> hapusSlot(int id) async {
    await _minta('DELETE', '/api/slot/$id');
  }
}
