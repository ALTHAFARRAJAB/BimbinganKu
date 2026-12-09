import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'bantuan.dart';

void main() {
  late Database db;
  setUp(() => db = bukaPenyimpanan(':memory:', seed: 'data/seed.json'));
  tearDown(() => db.close());

  // Seed: pengajuan 1 berstatus diajukan pada slot 1 milik Dosen Contoh A.
  Future<(int, dynamic)> putuskan(Object? isi, {String id = '1'}) =>
      kirimKe(db, 'PATCH', '/api/bimbingan/$id', isi);

  const setuju = {'status': 'disetujui', 'dosen': 'Dosen Contoh A'};
  const tolak = {'status': 'ditolak', 'dosen': 'Dosen Contoh A', 'alasanTolak': 'Jadwal rapat'};

  Future<Map<String, dynamic>> pengajuan() async {
    final (_, isi) = await kirimKe(db, 'GET', '/api/bimbingan');
    return (isi['data'] as List).first as Map<String, dynamic>;
  }

  Future<List<dynamic>> slotTerbuka() async {
    final (_, isi) = await kirimKe(db, 'GET', '/api/slot?terbuka=true');
    return [for (final s in isi['data'] as List) s['id']];
  }

  test('SCRUM-13 dosen pemilik menyetujui: 200, slot tetap terisi', () async {
    final (status, isi) = await putuskan({...setuju, 'alasanTolak': 'diabaikan'});
    expect(status, 200);
    expect(isi['data']['status'], 'disetujui');
    expect(isi['data']['alasanTolak'], isNull);
    expect(isi['data']['diubah'], isNot('2026-12-09T09:00:00Z'));
    expect(isi['data']['dibuat'], '2026-12-09T09:00:00Z');
    expect(await slotTerbuka(), [2, 3]);
  });

  test('SCRUM-13 dosen pemilik menolak: alasan tersimpan dan slot terbuka lagi', () async {
    final (status, isi) = await putuskan(tolak);
    expect(status, 200);
    expect(isi['data']['status'], 'ditolak');
    expect(isi['data']['alasanTolak'], 'Jadwal rapat');
    expect(await slotTerbuka(), [1, 2, 3]);
    final (baru, _) = await kirimKe(db, 'POST', '/api/bimbingan', {
      'slotId': 1,
      'mahasiswa': 'Mahasiswa Dua',
      'nim': '1111111111',
      'topik': 'Bab 2',
    });
    expect(baru, 201);
  });

  for (final alasan in [null, '', '   ', 5]) {
    test('SCRUM-13 menolak dengan alasanTolak "$alasan" ditolak 400', () async {
      final (status, isi) = await putuskan({...tolak, 'alasanTolak': alasan});
      expect(status, 400);
      expect(isi['detail'].keys, ['alasanTolak']);
      expect((await pengajuan())['status'], 'diajukan');
    });
  }

  for (final keputusan in [setuju, tolak]) {
    test('SCRUM-13 bukan pemilik slot tidak bisa ${keputusan['status']}: 403', () async {
      for (final dosen in ['Dosen Contoh B', 'dosen contoh a']) {
        expect((await putuskan({...keputusan, 'dosen': dosen})).$1, 403, reason: dosen);
      }
      expect((await pengajuan())['status'], 'diajukan');
      expect(await slotTerbuka(), [2, 3]);
    });
  }

  for (final awal in ['disetujui', 'ditolak', 'dibatalkan', 'selesai']) {
    test('SCRUM-13 pengajuan $awal tidak bisa diputuskan lagi: 400', () async {
      db.execute('UPDATE bimbingan SET status = ?', [awal]);
      expect((await putuskan(setuju)).$1, 400);
      expect((await putuskan(tolak)).$1, 400);
      expect((await pengajuan())['status'], awal);
    });
  }

  test('SCRUM-13 dua keputusan bersamaan: hanya satu yang berlaku', () async {
    final hasil = await Future.wait([putuskan(setuju), putuskan(tolak)]);
    expect([for (final (status, _) in hasil) status], unorderedEquals([200, 400]));
  });

  for (final (field, nilai) in <(String, Object?)>[
    ('status', null),
    ('status', 'diajukan'),
    ('status', 'ngawur'),
    ('dosen', null),
    ('dosen', ' '),
  ]) {
    test('SCRUM-13 PATCH $field = $nilai ditolak 400', () async {
      final (status, isi) = await putuskan({...setuju, field: nilai});
      expect(status, 400);
      expect(isi['detail'].keys, [field]);
    });
  }

  test('SCRUM-13 id tak ada merespons 404 dan isi bukan objek JSON 400', () async {
    for (final id in ['99', 'abc', '99999999999999999999']) {
      expect((await putuskan(setuju, id: id)).$1, 404, reason: id);
    }
    expect((await putuskan('bukan json')).$1, 400);
  });
}
