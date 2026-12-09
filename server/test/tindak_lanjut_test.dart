import 'dart:convert';

import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'bantuan.dart';

void main() {
  late Database db;
  setUp(() => db = bukaPenyimpanan(':memory:', seed: 'data/seed.json'));
  tearDown(() => db.close());

  // Seed: pengajuan 1 (NIM 0000000000) pada slot 1 milik Dosen Contoh A.
  Future<(int, dynamic)> patch(Map<String, Object?> isi, {String id = '1'}) =>
      kirimKe(db, 'PATCH', '/api/bimbingan/$id', isi);

  const centang = {'nim': '0000000000', 'butir': 0, 'selesai': true};

  void selesaiDenganButir() => db.execute('UPDATE bimbingan SET status = ?, tindakLanjut = ?', [
    'selesai',
    jsonEncode([
      {'teks': 'Revisi bab 1', 'selesai': false},
      {'teks': 'Kirim daftar pustaka', 'selesai': false},
    ]),
  ]);

  Future<List<dynamic>> daftarButir() async {
    final (_, isi) = await kirimKe(db, 'GET', '/api/bimbingan');
    return (isi['data'] as List).first['tindakLanjut'] as List;
  }

  test('SCRUM-15 dosen menyimpan daftar tindak lanjut saat menyelesaikan', () async {
    db.execute("UPDATE bimbingan SET status = 'disetujui'");
    final (status, isi) = await patch({
      'status': 'selesai',
      'dosen': 'Dosen Contoh A',
      'catatan': 'Lanjut bab 2',
      'tindakLanjut': ['  Revisi bab 1 ', 'Kirim daftar pustaka'],
    });
    expect(status, 200);
    expect(isi['data']['tindakLanjut'], [
      {'teks': 'Revisi bab 1', 'selesai': false},
      {'teks': 'Kirim daftar pustaka', 'selesai': false},
    ]);
    expect(await daftarButir(), hasLength(2));
  });

  for (final daftar in [null, <String>[]]) {
    test('SCRUM-15 selesai dengan tindakLanjut $daftar menghasilkan daftar kosong', () async {
      db.execute("UPDATE bimbingan SET status = 'disetujui'");
      final (status, isi) = await patch({
        'status': 'selesai',
        'dosen': 'Dosen Contoh A',
        'catatan': 'Cukup',
        'tindakLanjut': daftar,
      });
      expect(status, 200);
      expect(isi['data']['tindakLanjut'], isEmpty);
    });
  }

  for (final salah in <Object>[
    'Revisi',
    [1],
    [''],
    ['ok', '  '],
    [
      {'teks': 'x'},
    ],
  ]) {
    test('SCRUM-15 selesai dengan tindakLanjut $salah ditolak 400', () async {
      db.execute("UPDATE bimbingan SET status = 'disetujui'");
      final (status, isi) = await patch({
        'status': 'selesai',
        'dosen': 'Dosen Contoh A',
        'catatan': 'Cukup',
        'tindakLanjut': salah,
      });
      expect(status, 400);
      expect(isi['detail'].keys, ['tindakLanjut']);
      expect(db.select('SELECT status FROM bimbingan').first['status'], 'disetujui');
    });
  }

  test('SCRUM-15 mahasiswa mencentang satu butir dan tersimpan, lalu bisa dicabut', () async {
    selesaiDenganButir();
    final (status, isi) = await patch({...centang, 'butir': 1});
    expect(status, 200);
    expect([for (final b in isi['data']['tindakLanjut']) b['selesai']], [false, true]);
    expect([for (final b in await daftarButir()) b['selesai']], [false, true]);

    await patch(centang);
    expect([for (final b in await daftarButir()) b['selesai']], [true, true]);
    await patch({...centang, 'butir': 1, 'selesai': false});
    expect([for (final b in await daftarButir()) b['selesai']], [true, false]);
    expect((await daftarButir()).map((b) => b['teks']), ['Revisi bab 1', 'Kirim daftar pustaka']);
  });

  test('SCRUM-15 dosen pemilik slot juga boleh mencentang', () async {
    selesaiDenganButir();
    expect((await patch({'dosen': 'Dosen Contoh A', 'butir': 0, 'selesai': true})).$1, 200);
  });

  for (final (nama, isi) in <(String, Map<String, Object?>)>[
    ('nim lain', {...centang, 'nim': '1111111111'}),
    ('dosen lain', {'dosen': 'Dosen Contoh B', 'butir': 0, 'selesai': true}),
    ('nim benar tetapi dosen salah', {...centang, 'dosen': 'Dosen Contoh B'}),
  ]) {
    test('SCRUM-15 $nama ditolak 403 dan tidak mengubah apa pun', () async {
      selesaiDenganButir();
      expect((await patch(isi)).$1, 403);
      expect([for (final b in await daftarButir()) b['selesai']], [false, false]);
    });
  }

  for (final status in ['diajukan', 'disetujui', 'ditolak', 'dibatalkan']) {
    test('SCRUM-15 mencentang pada pengajuan $status ditolak 400', () async {
      db.execute('UPDATE bimbingan SET status = ?', [status]);
      expect((await patch(centang)).$1, 400);
    });
  }

  for (final (field, nilai) in <(String, Object?)>[
    ('butir', -1),
    ('butir', 2),
    ('butir', 99),
    ('butir', '0'),
    ('butir', 0.5),
    ('butir', null),
    ('selesai', 'true'),
    ('selesai', 1),
    ('selesai', null),
  ]) {
    test('SCRUM-15 centang dengan $field = $nilai ditolak 400', () async {
      selesaiDenganButir();
      final (status, isi) = await patch({...centang, field: nilai});
      expect(status, 400);
      expect(isi['detail'].keys, [field]);
      expect([for (final b in await daftarButir()) b['selesai']], [false, false]);
    });
  }

  test('SCRUM-15 centang tanpa identitas atau dengan identitas kosong ditolak 400', () async {
    selesaiDenganButir();
    expect((await patch({'butir': 0, 'selesai': true})).$1, 400);
    expect((await patch({...centang, 'nim': '  '})).$1, 400);
    expect((await patch({...centang, 'nim': 5})).$1, 400);
  });

  test('SCRUM-15 id bimbingan tak ditemukan merespons 404', () async {
    for (final id in ['99', '99999999999999999999']) {
      expect((await patch(centang, id: id)).$1, 404, reason: id);
    }
  });
}
