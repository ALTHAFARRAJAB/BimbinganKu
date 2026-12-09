import 'dart:convert';

import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:shelf/shelf.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../bin/server.dart';

void main() {
  late Database db;
  setUp(() => db = bukaPenyimpanan(':memory:', seed: 'data/seed.json'));
  tearDown(() => db.close());

  Future<(int, dynamic)> kirim(String metode, String jalur, [Object? isi]) async {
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

  Future<List<int>> idSlot([String kueri = '']) async {
    final (_, isi) = await kirim('GET', '/api/slot$kueri');
    return [for (final slot in isi['data'] as List) slot['id'] as int];
  }

  test('SCRUM-11 GET /api/slot mengembalikan daftar dengan total dan terisi bool', () async {
    final (status, isi) = await kirim('GET', '/api/slot');
    expect(status, 200);
    expect(isi['total'], 3);
    expect(isi['data'].first, {
      'id': 1,
      'dosen': 'Dosen Contoh A',
      'tanggal': '2026-12-14',
      'jamMulai': '09.00',
      'jamSelesai': '10.00',
      'lokasi': 'Ruang Dosen 301',
      'terisi': true,
    });
  });

  test('SCRUM-11 GET /api/slot disaring menurut dosen dan terbuka', () async {
    expect(await idSlot('?dosen=Dosen%20Contoh%20A'), [1, 2]);
    expect(await idSlot('?terbuka=true'), [2, 3]);
    expect(await idSlot('?dosen=Dosen%20Contoh%20A&terbuka=true'), [2]);
    expect(await idSlot('?dosen=&terbuka='), [1, 2, 3]);
  });

  Map<String, Object?> slotBaru([Map<String, Object?> ganti = const {}]) => {
    'dosen': 'Dosen Contoh A',
    'tanggal': '2026-12-14',
    'jamMulai': '10.00',
    'jamSelesai': '11.00',
    'lokasi': 'Ruang Dosen 301',
    ...ganti,
  };

  test('SCRUM-11 POST data valid merespons 201 dan slot tersimpan', () async {
    final (status, isi) = await kirim('POST', '/api/slot', slotBaru({'terisi': true, 'id': 99}));
    expect(status, 201);
    expect(isi['data'], {...slotBaru(), 'id': 4, 'terisi': false});
    expect(await idSlot(), contains(4));
  });

  // Slot seed 1: Dosen Contoh A, 2026-12-14, 09.00 sampai 10.00.
  for (final (nama, mulai, selesai) in [
    ('sama persis', '09.00', '10.00'),
    ('menimpa awal', '08.30', '09.30'),
    ('menimpa akhir', '09.59', '10.30'),
    ('di dalam', '09.15', '09.45'),
    ('melingkupi', '08.00', '11.00'),
  ]) {
    test('SCRUM-11 POST bentrok ($nama) merespons 409 tanpa menyimpan', () async {
      final (status, isi) = await kirim(
        'POST',
        '/api/slot',
        slotBaru({'jamMulai': mulai, 'jamSelesai': selesai}),
      );
      expect(status, 409);
      expect(isi['error'], isNotEmpty);
      expect(await idSlot(), [1, 2, 3]);
    });
  }

  for (final (nama, ganti) in <(String, Map<String, Object?>)>[
    ('bersambung sesudah', {}),
    ('bersambung sebelum', {'jamMulai': '08.00', 'jamSelesai': '09.00'}),
    ('dosen lain', {'dosen': 'Dosen Contoh B', 'jamMulai': '09.00', 'jamSelesai': '10.00'}),
    ('tanggal lain', {'tanggal': '2026-12-17', 'jamMulai': '09.00', 'jamSelesai': '10.00'}),
  ]) {
    test('SCRUM-11 POST tidak bentrok ($nama) merespons 201', () async {
      expect((await kirim('POST', '/api/slot', slotBaru(ganti))).$1, 201);
    });
  }

  for (final (field, nilai) in <(String, Object?)>[
    ('dosen', null),
    ('dosen', '   '),
    ('lokasi', 5),
    ('tanggal', '14-12-2026'),
    ('tanggal', '2026-02-30'),
    ('jamMulai', '9.00'),
    ('jamMulai', '24.00'),
    ('jamSelesai', '10:30'),
    ('jamSelesai', '10.00'),
    ('jamSelesai', '09.00'),
  ]) {
    test('SCRUM-11 POST $field = $nilai ditolak 400', () async {
      final (status, isi) = await kirim('POST', '/api/slot', slotBaru({field: nilai}));
      expect(status, 400);
      expect(isi['detail'].keys, [field]);
    });
  }

  test('SCRUM-11 POST isi bukan objek JSON ditolak 400', () async {
    for (final isi in ['', 'bukan json', '[1]', 'null']) {
      expect((await kirim('POST', '/api/slot', isi)).$1, 400, reason: isi);
    }
  });

  test('SCRUM-11 PUT mengubah slot; jam yang menimpa dirinya sendiri bukan bentrok', () async {
    final ubah = slotBaru({'jamMulai': '09.30', 'jamSelesai': '10.30', 'lokasi': 'Lab 1'});
    final (status, isi) = await kirim('PUT', '/api/slot/1', ubah);
    expect(status, 200);
    expect(isi['data'], {...ubah, 'id': 1, 'terisi': true});
  });

  test('SCRUM-11 PUT bentrok dengan slot lain dosen yang sama merespons 409', () async {
    final (status, _) = await kirim(
      'PUT',
      '/api/slot/2',
      slotBaru({'jamMulai': '09.00', 'jamSelesai': '10.00'}),
    );
    expect(status, 409);
    final (_, isi) = await kirim('GET', '/api/slot');
    expect(isi['data'][1]['tanggal'], '2026-12-15');
  });

  test('SCRUM-11 PUT id tak dikenal 404 dan data tidak valid 400', () async {
    for (final id in ['99', 'abc', '99999999999999999999']) {
      expect((await kirim('PUT', '/api/slot/$id', slotBaru())).$1, 404, reason: id);
    }
    expect((await kirim('PUT', '/api/slot/2', slotBaru({'dosen': ''}))).$1, 400);
  });

  test('SCRUM-11 DELETE slot tanpa pengajuan merespons 204 tanpa isi', () async {
    expect(await kirim('DELETE', '/api/slot/2'), (204, null));
    expect(await idSlot(), [1, 3]);
    expect((await kirim('DELETE', '/api/slot/2')).$1, 404);
    expect((await kirim('PUT', '/api/slot/2', slotBaru())).$1, 404);
  });

  test('SCRUM-11 waktu slot yang sudah dihapus bisa dibuka lagi', () async {
    await kirim('DELETE', '/api/slot/2');
    final sama = slotBaru({'tanggal': '2026-12-15', 'jamMulai': '13.00', 'jamSelesai': '14.00'});
    expect((await kirim('POST', '/api/slot', sama)).$1, 201);
  });

  for (final status in ['diajukan', 'disetujui']) {
    test('SCRUM-11 DELETE slot dengan pengajuan $status merespons 409', () async {
      db.execute('UPDATE bimbingan SET status = ?', [status]);
      expect((await kirim('DELETE', '/api/slot/1')).$1, 409);
      expect(await idSlot(), contains(1));
    });
  }

  for (final status in ['ditolak', 'dibatalkan', 'selesai']) {
    test('SCRUM-11 DELETE slot berriwayat $status merespons 204, riwayat tetap ada', () async {
      db.execute('UPDATE bimbingan SET status = ?', [status]);
      expect((await kirim('DELETE', '/api/slot/1')).$1, 204);
      expect(await idSlot(), [2, 3]);
      expect(db.select('SELECT 1 FROM bimbingan WHERE slotId = 1'), hasLength(1));
    });
  }

  test('SCRUM-11 DELETE id tak dikenal merespons 404', () async {
    expect((await kirim('DELETE', '/api/slot/99')).$1, 404);
    for (final id in ['abc', '0x2', '+2', '%202']) {
      expect((await kirim('DELETE', '/api/slot/$id')).$1, 404, reason: id);
    }
    expect(await idSlot(), [1, 2, 3]);
  });
}
