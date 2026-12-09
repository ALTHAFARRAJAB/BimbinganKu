import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'bantuan.dart';

void main() {
  late Database db;
  setUp(() => db = bukaPenyimpanan(':memory:', seed: 'data/seed.json'));
  tearDown(() => db.close());

  Future<(int, dynamic)> kirim(String metode, String jalur, [Object? isi]) =>
      kirimKe(db, metode, jalur, isi);

  // Slot seed 2 masih kosong; slot 1 sudah diisi.
  Map<String, Object?> pengajuan([Map<String, Object?> ganti = const {}]) => {
    'slotId': 2,
    'mahasiswa': 'Mahasiswa Dua',
    'nim': '1111111111',
    'topik': 'Bab 2',
    'tautanDokumen': 'https://docs.example.com/bab2',
    ...ganti,
  };

  Future<List<dynamic>> daftar([String kueri = '']) async {
    final (status, isi) = await kirim('GET', '/api/bimbingan$kueri');
    expect(status, 200);
    expect(isi['total'], (isi['data'] as List).length);
    return isi['data'] as List;
  }

  test('SCRUM-12 POST pada slot tersedia merespons 201 berstatus diajukan', () async {
    final (status, isi) = await kirim(
      'POST',
      '/api/bimbingan',
      pengajuan({'status': 'selesai', 'catatan': 'curang', 'id': 99}),
    );
    expect(status, 201);
    final data = isi['data'] as Map<String, dynamic>;
    expect(data.remove('dibuat'), data.remove('diubah'));
    expect(data, {
      ...pengajuan(),
      'id': 2,
      'slot': {
        'tanggal': '2026-12-15',
        'jamMulai': '13.00',
        'jamSelesai': '14.00',
        'lokasi': 'https://meet.example.com/bimbingan',
      },
      'status': 'diajukan',
      'alasanTolak': null,
      'catatan': null,
      'tindakLanjut': [],
      'kesiapan': null,
    });
    final (_, slot) = await kirim('GET', '/api/slot?terbuka=true');
    expect([for (final s in slot['data'] as List) s['id']], [3]);
  });

  test('SCRUM-12 POST pada slot terisi merespons 409 tanpa menyimpan', () async {
    expect((await kirim('POST', '/api/bimbingan', pengajuan({'slotId': 1}))).$1, 409);
    expect(await daftar(), hasLength(1));
  });

  test('SCRUM-12 dua pengajuan bersamaan ke slot sama: satu 201, satu 409', () async {
    final hasil = await Future.wait([
      kirim('POST', '/api/bimbingan', pengajuan()),
      kirim('POST', '/api/bimbingan', pengajuan({'nim': '2222222222'})),
    ]);
    expect([for (final (status, _) in hasil) status], unorderedEquals([201, 409]));
    expect(await daftar(), hasLength(2));
  });

  test('SCRUM-12 POST ke slot tak ada atau sudah dihapus merespons 404', () async {
    await kirim('DELETE', '/api/slot/3');
    for (final slotId in [3, 99, 0, -1]) {
      final (status, _) = await kirim('POST', '/api/bimbingan', pengajuan({'slotId': slotId}));
      expect(status, 404, reason: '$slotId');
    }
  });

  for (final tautan in [null, '', '  ']) {
    test('SCRUM-12 POST tautanDokumen "$tautan" diterima sebagai kosong', () async {
      final (status, isi) = await kirim(
        'POST',
        '/api/bimbingan',
        pengajuan({'tautanDokumen': tautan}),
      );
      expect(status, 201);
      expect(isi['data']['tautanDokumen'], isNull);
    });
  }

  for (final (field, nilai) in <(String, Object?)>[
    ('slotId', null),
    ('slotId', '2'),
    ('slotId', 2.5),
    ('mahasiswa', '  '),
    ('nim', 1111111111),
    ('topik', ''),
    ('tautanDokumen', 5),
    ('tautanDokumen', 'bab2.pdf'),
    ('tautanDokumen', 'javascript:alert(1)'),
    ('tautanDokumen', 'https://'),
  ]) {
    test('SCRUM-12 POST $field = $nilai ditolak 400', () async {
      final (status, isi) = await kirim('POST', '/api/bimbingan', pengajuan({field: nilai}));
      expect(status, 400);
      expect(isi['detail'].keys, [field]);
      expect(await daftar(), hasLength(1));
    });
  }

  test('SCRUM-12 POST isi bukan objek JSON ditolak 400', () async {
    for (final isi in ['', 'bukan json', '[1]']) {
      expect((await kirim('POST', '/api/bimbingan', isi)).$1, 400, reason: isi);
    }
  });

  test('SCRUM-12 GET /api/bimbingan disaring menurut mahasiswa, dosen, dan status', () async {
    await kirim('POST', '/api/bimbingan', pengajuan({'slotId': 3}));
    db.execute("UPDATE bimbingan SET status = 'disetujui' WHERE id = 1");

    Future<List<dynamic>> id(String kueri) async => [for (final b in await daftar(kueri)) b['id']];

    expect(await id(''), [1, 2]);
    expect(await id('?mahasiswa=Mahasiswa%20Dua'), [2]);
    expect(await id('?dosen=Dosen%20Contoh%20A'), [1]);
    expect(await id('?status=disetujui'), [1]);
    expect(await id('?dosen=Dosen%20Contoh%20B&status=disetujui'), isEmpty);
    expect(await id('?mahasiswa=&dosen=&status='), [1, 2]);
  });

  test('SCRUM-12 GET tetap memuat riwayat yang slotnya sudah dihapus', () async {
    db.execute("UPDATE bimbingan SET status = 'selesai'");
    expect((await kirim('DELETE', '/api/slot/1')).$1, 204);
    expect((await daftar()).single['slot']['lokasi'], 'Ruang Dosen 301');
  });
}
