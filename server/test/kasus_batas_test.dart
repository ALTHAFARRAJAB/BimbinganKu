// SCRUM-17: kasus batas lintas endpoint. Kasus per tiket ada di berkas tes masing-masing:
//   bentrok slot di batas waktu persis ........ slot_test.dart
//   penolakan tanpa alasan ..................... keputusan_test.dart
//   pembatalan oleh bukan pemilik .............. penyelesaian_test.dart
//   penyelesaian tanpa catatan ................. penyelesaian_test.dart
// Berkas ini menambah: matriks perpindahan status, bentrok bersamaan, batas jam dan tanggal,
// bentuk galat docs/kontrak.md Bagian 3, dan satu alur lengkap.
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

  Map<String, Object?> slotBaru([Map<String, Object?> ganti = const {}]) => {
    'dosen': 'Dosen Contoh C',
    'tanggal': '2027-01-04',
    'jamMulai': '09.00',
    'jamSelesai': '10.00',
    'lokasi': 'Lab 3',
    ...ganti,
  };

  Map<String, Object?> pengajuan(int slotId, String nim) => {
    'slotId': slotId,
    'mahasiswa': 'Mahasiswa $nim',
    'nim': nim,
    'topik': 'Bab 1',
  };

  group('SCRUM-17 perpindahan status', () {
    // Seed: pengajuan 1 (NIM 0000000000) pada slot 1 milik Dosen Contoh A.
    const sah = {
      'disetujui': 'diajukan',
      'ditolak': 'diajukan',
      'selesai': 'disetujui',
      'dibatalkan': 'diajukan',
    };
    const badan = <String, Map<String, Object?>>{
      'disetujui': {'dosen': 'Dosen Contoh A'},
      'ditolak': {'dosen': 'Dosen Contoh A', 'alasanTolak': 'Penuh'},
      'selesai': {'dosen': 'Dosen Contoh A', 'catatan': 'Baik'},
      'dibatalkan': {'nim': '0000000000'},
    };
    for (final MapEntry(key: tujuan, value: asalSah) in sah.entries) {
      for (final asal in ['diajukan', 'disetujui', 'ditolak', 'dibatalkan', 'selesai']) {
        final kode = asal == asalSah ? 200 : 400;
        test('$asal menjadi $tujuan merespons $kode', () async {
          db.execute('UPDATE bimbingan SET status = ?', [asal]);
          final (status, _) = await kirim('PATCH', '/api/bimbingan/1', {
            'status': tujuan,
            ...badan[tujuan]!,
          });
          expect(status, kode);
          final sekarang = db.select('SELECT status FROM bimbingan').first['status'];
          expect(sekarang, kode == 200 ? tujuan : asal);
        });
      }
    }
  });

  group('SCRUM-17 slot', () {
    test('dua pembukaan slot yang bentrok bersamaan: satu 201, satu 409', () async {
      final hasil = await Future.wait([
        kirim('POST', '/api/slot', slotBaru()),
        kirim('POST', '/api/slot', slotBaru({'jamMulai': '09.30', 'jamSelesai': '10.30'})),
      ]);
      expect([for (final (status, _) in hasil) status], unorderedEquals([201, 409]));
      final (_, isi) = await kirim('GET', '/api/slot?dosen=Dosen%20Contoh%20C');
      expect(isi['total'], 1);
    });

    for (final (nama, ganti, kode) in <(String, Map<String, Object?>, int)>[
      ('awal hari satu menit', {'jamMulai': '00.00', 'jamSelesai': '00.01'}, 201),
      ('akhir hari satu menit', {'jamMulai': '23.58', 'jamSelesai': '23.59'}, 201),
      ('durasi nol di akhir hari', {'jamMulai': '23.59', 'jamSelesai': '23.59'}, 400),
      ('durasi nol di awal hari', {'jamMulai': '00.00', 'jamSelesai': '00.00'}, 400),
      ('jam 24.00', {'jamSelesai': '24.00'}, 400),
      ('menit 60', {'jamMulai': '09.60'}, 400),
      ('29 Februari tahun kabisat', {'tanggal': '2028-02-29'}, 201),
      ('29 Februari bukan tahun kabisat', {'tanggal': '2027-02-29'}, 400),
      ('bulan 13', {'tanggal': '2027-13-01'}, 400),
      ('hari 00', {'tanggal': '2027-01-00'}, 400),
    ]) {
      test('POST slot $nama merespons $kode', () async {
        expect((await kirim('POST', '/api/slot', slotBaru(ganti))).$1, kode);
      });
    }
  });

  group('SCRUM-17 bentuk galat sesuai kontrak Bagian 3', () {
    final lama = {'status': 'selesai', 'dosen': 'Dosen Contoh A', 'catatan': 'Baik'};
    final kasus = <(String, String, Object?, int)>[
      ('GET', '/api/tidak-ada', null, 404),
      ('GET', '/api/slot/1', null, 404),
      ('POST', '/api/slot', 'bukan json', 400),
      ('POST', '/api/slot', {'dosen': 'Dosen Contoh A', 'tanggal': '2026-12-14'}, 400),
      (
        'POST',
        '/api/slot',
        {...slotBaru(), 'dosen': 'Dosen Contoh A', 'tanggal': '2026-12-14'},
        409,
      ),
      ('PUT', '/api/slot/99', slotBaru(), 404),
      ('DELETE', '/api/slot/99', null, 404),
      ('DELETE', '/api/slot/1', null, 409),
      ('POST', '/api/bimbingan', <String, Object?>{}, 400),
      ('POST', '/api/bimbingan', {...pengajuan(99, '1')}, 404),
      ('POST', '/api/bimbingan', {...pengajuan(1, '1')}, 409),
      ('PATCH', '/api/bimbingan/99', lama, 404),
      ('PATCH', '/api/bimbingan/1', lama, 400),
      ('PATCH', '/api/bimbingan/1', {...lama, 'dosen': 'Dosen Contoh B'}, 403),
      ('PATCH', '/api/bimbingan/1', {'nim': '0000000000', 'butir': 0, 'selesai': true}, 400),
    ];
    for (final (metode, jalur, isi, kode) in kasus) {
      test('$metode $jalur merespons $kode berbentuk {error, detail}', () async {
        final (status, badan) = await kirim(metode, jalur, isi);
        expect(status, kode);
        expect((badan as Map).keys, unorderedEquals(['error', 'detail']));
        expect(badan['error'], isA<String>().having((e) => e, 'tidak kosong', isNotEmpty));
        expect(badan['detail'], isA<Map>());
      });
    }
  });

  test('SCRUM-17 alur lengkap: buka slot, ajukan, setujui, selesai, centang, kesiapan', () async {
    expect((await kirim('POST', '/api/slot', slotBaru())).$1, 201);
    expect((await kirim('POST', '/api/slot', slotBaru({'jamMulai': '09.59'}))).$1, 409);
    expect((await kirim('POST', '/api/slot', slotBaru({'tanggal': '2027-01-11'}))).$1, 201);

    expect((await kirim('POST', '/api/bimbingan', pengajuan(4, 'N1'))).$1, 201);
    expect((await kirim('POST', '/api/bimbingan', pengajuan(4, 'N2'))).$1, 409);
    expect((await kirim('DELETE', '/api/slot/4')).$1, 409);

    const setuju = {'status': 'disetujui', 'dosen': 'Dosen Contoh C'};
    expect((await kirim('PATCH', '/api/bimbingan/2', {...setuju, 'dosen': 'Dosen A'})).$1, 403);
    expect(
      (await kirim('PATCH', '/api/bimbingan/2', {'status': 'dibatalkan', 'nim': 'N2'})).$1,
      403,
    );
    expect((await kirim('PATCH', '/api/bimbingan/2', setuju)).$1, 200);
    expect((await kirim('PATCH', '/api/bimbingan/2', setuju)).$1, 400);

    final selesai = {'status': 'selesai', 'dosen': 'Dosen Contoh C'};
    expect((await kirim('PATCH', '/api/bimbingan/2', selesai)).$1, 400);
    final (status, isi) = await kirim('PATCH', '/api/bimbingan/2', {
      ...selesai,
      'catatan': 'Lanjut bab 2',
      'tindakLanjut': ['Revisi', 'Kirim pustaka'],
    });
    expect(status, 200);
    expect(isi['data']['tindakLanjut'], hasLength(2));
    expect(
      (await kirim('PATCH', '/api/bimbingan/2', {'nim': 'N1', 'butir': 0, 'selesai': true})).$1,
      200,
    );

    final (st, baru) = await kirim('POST', '/api/bimbingan', pengajuan(5, 'N1'));
    expect(st, 201);
    expect(baru['data']['kesiapan'], {'selesai': 1, 'total': 2, 'dariBimbinganId': 2});

    expect((await kirim('DELETE', '/api/slot/4')).$1, 204);
    final (_, daftar) = await kirim('GET', '/api/bimbingan?mahasiswa=Mahasiswa%20N1');
    expect(daftar['total'], 2);
  });

  test('SCRUM-17 ditolak lalu slot dipakai mahasiswa lain, riwayat penolakan tetap ada', () async {
    const tolak = {'status': 'ditolak', 'dosen': 'Dosen Contoh A', 'alasanTolak': 'Bentrok rapat'};
    expect((await kirim('PATCH', '/api/bimbingan/1', tolak)).$1, 200);
    expect((await kirim('POST', '/api/bimbingan', pengajuan(1, 'N2'))).$1, 201);
    expect((await kirim('POST', '/api/bimbingan', pengajuan(1, 'N3'))).$1, 409);
    final (_, ditolak) = await kirim('GET', '/api/bimbingan?status=ditolak');
    expect(ditolak['data'].single['alasanTolak'], 'Bentrok rapat');
  });
}
