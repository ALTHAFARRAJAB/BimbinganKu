import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'bantuan.dart';

void main() {
  late Database db;
  setUp(() => db = bukaPenyimpanan(':memory:', seed: 'data/seed.json'));
  tearDown(() => db.close());

  // Seed: pengajuan 1 (NIM 0000000000) berstatus diajukan pada slot 1 milik Dosen Contoh A.
  Future<(int, dynamic)> ubah(Map<String, Object?> isi) =>
      kirimKe(db, 'PATCH', '/api/bimbingan/1', isi);

  const selesai = {'status': 'selesai', 'dosen': 'Dosen Contoh A', 'catatan': 'Perbaiki rumusan'};
  const batal = {'status': 'dibatalkan', 'nim': '0000000000'};

  void jadikan(String status) => db.execute('UPDATE bimbingan SET status = ?', [status]);

  String statusKini() => db.select('SELECT status FROM bimbingan').first['status'] as String;

  Future<(int, dynamic)> ajukanSlot1() => kirimKe(db, 'POST', '/api/bimbingan', {
    'slotId': 1,
    'mahasiswa': 'Mahasiswa Dua',
    'nim': '1111111111',
    'topik': 'Bab 2',
  });

  test('SCRUM-14 menyelesaikan menyimpan catatan dan slot tetap terisi', () async {
    jadikan('disetujui');
    final (status, isi) = await ubah(selesai);
    expect(status, 200);
    expect(isi['data']['status'], 'selesai');
    expect(isi['data']['catatan'], 'Perbaiki rumusan');
    expect(isi['data']['diubah'], isNot('2026-12-09T09:00:00Z'));
    expect((await ajukanSlot1()).$1, 409);
  });

  for (final catatan in [null, '', '  ', 5]) {
    test('SCRUM-14 menyelesaikan dengan catatan "$catatan" ditolak 400', () async {
      jadikan('disetujui');
      final (status, isi) = await ubah({...selesai, 'catatan': catatan});
      expect(status, 400);
      expect(isi['detail'].keys, ['catatan']);
      expect(statusKini(), 'disetujui');
    });
  }

  test('SCRUM-14 dosen lain tidak bisa menyelesaikan: 403', () async {
    jadikan('disetujui');
    expect((await ubah({...selesai, 'dosen': 'Dosen Contoh B'})).$1, 403);
    expect(statusKini(), 'disetujui');
  });

  test('SCRUM-14 pengaju membatalkan: riwayat tersimpan dan slot terbuka lagi', () async {
    final (status, isi) = await ubah(batal);
    expect(status, 200);
    expect(isi['data']['status'], 'dibatalkan');
    final (_, daftar) = await kirimKe(db, 'GET', '/api/bimbingan?status=dibatalkan');
    expect(daftar['total'], 1);
    expect((await ajukanSlot1()).$1, 201);
  });

  test('SCRUM-14 mahasiswa lain atau dosen tidak bisa membatalkan', () async {
    expect((await ubah({...batal, 'nim': '1111111111'})).$1, 403);
    final (status, isi) = await ubah({'status': 'dibatalkan', 'dosen': 'Dosen Contoh A'});
    expect(status, 400);
    expect(isi['detail'].keys, ['nim']);
    expect(statusKini(), 'diajukan');
  });

  for (final (isi, asal) in [
    (selesai, ['diajukan', 'ditolak', 'dibatalkan', 'selesai']),
    (batal, ['disetujui', 'ditolak', 'dibatalkan', 'selesai']),
  ]) {
    for (final status in asal) {
      test('SCRUM-14 $status tidak bisa menjadi ${isi['status']}: 400', () async {
        jadikan(status);
        expect((await ubah(isi)).$1, 400);
        expect(statusKini(), status);
      });
    }
  }
}
