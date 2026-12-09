import 'dart:convert';

import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import 'bantuan.dart';

void main() {
  late Database db;
  setUp(() => db = bukaPenyimpanan(':memory:', seed: 'data/seed.json'));
  tearDown(() => db.close());

  // Seed: slot 1 (Dosen Contoh A, 2026-12-14 09.00) berisi bimbingan 1 (NIM 0000000000, diajukan);
  // slot 2 (A, 2026-12-15 13.00) dan slot 3 (Dosen Contoh B, 2026-12-16 10.00) kosong.
  List<Map<String, Object>> butir(int selesai, int total) => [
    for (var i = 0; i < total; i++) {'teks': 'Butir $i', 'selesai': i < selesai},
  ];

  void atur(int id, String status, [List<Map<String, Object>>? daftar]) => db.execute(
    'UPDATE bimbingan SET status = ?, tindakLanjut = ? WHERE id = ?',
    [status, jsonEncode(daftar ?? []), id],
  );

  /// Slot baru milik dosen, dengan bimbingan berstatus selesai; mengembalikan id bimbingannya.
  int riwayat({
    required String dosen,
    required String tanggal,
    String jam = '09.00',
    String nim = '0000000000',
    String status = 'selesai',
    List<Map<String, Object>>? daftar,
  }) {
    db.execute(
      'INSERT INTO slot (dosen, tanggal, jamMulai, jamSelesai, lokasi, terisi) '
      "VALUES (?, ?, ?, '23.00', 'Lab', 1)",
      [dosen, tanggal, jam],
    );
    db.execute(
      'INSERT INTO bimbingan (slotId, mahasiswa, nim, topik, status, tindakLanjut, dibuat, diubah) '
      "VALUES (?, 'Mahasiswa Contoh', ?, 'Topik', ?, ?, 'x', 'x')",
      [db.lastInsertRowId, nim, status, jsonEncode(daftar ?? butir(0, 1))],
    );
    return db.lastInsertRowId;
  }

  Future<Object?> kesiapanPengajuanBaru({int slotId = 2, String nim = '0000000000'}) async {
    final (status, isi) = await kirimKe(db, 'POST', '/api/bimbingan', {
      'slotId': slotId,
      'mahasiswa': 'Mahasiswa Contoh',
      'nim': nim,
      'topik': 'Bab 3',
    });
    expect(status, 201);
    return isi['data']['kesiapan'];
  }

  Future<Object?> kesiapan(int id) async {
    final (_, isi) = await kirimKe(db, 'GET', '/api/bimbingan');
    return (isi['data'] as List).firstWhere((b) => b['id'] == id)['kesiapan'];
  }

  test('SCRUM-16 bimbingan selesai dengan 3 butir, 2 selesai: kesiapan 2 dari 3', () async {
    atur(1, 'selesai', butir(2, 3));
    final hasil = {'selesai': 2, 'total': 3, 'dariBimbinganId': 1};
    expect(await kesiapanPengajuanBaru(), hasil);
    expect(await kesiapan(2), hasil);
  });

  test('SCRUM-16 belum pernah selesai: kesiapan null dan pengajuan tetap diterima', () async {
    expect(await kesiapanPengajuanBaru(), isNull);
    expect(await kesiapan(1), isNull);
  });

  test('SCRUM-16 bimbingan sebelumnya tanpa tindak lanjut: kesiapan null', () async {
    atur(1, 'selesai', []);
    expect(await kesiapanPengajuanBaru(), isNull);
  });

  test('SCRUM-16 hanya bimbingan selesai yang dihitung', () async {
    for (final status in ['diajukan', 'disetujui', 'ditolak', 'dibatalkan']) {
      atur(1, status, butir(1, 2));
      expect(await kesiapanPengajuanBaru(), isNull, reason: status);
      db.execute('DELETE FROM bimbingan WHERE id > 1');
      db.execute('UPDATE slot SET terisi = 0 WHERE id = 2');
    }
  });

  test('SCRUM-16 dosen atau mahasiswa lain tidak dihitung', () async {
    atur(1, 'selesai', butir(1, 2));
    expect(await kesiapanPengajuanBaru(slotId: 3), isNull);
    expect(await kesiapanPengajuanBaru(nim: '1111111111'), isNull);
  });

  test('SCRUM-16 yang terbaru menang, dan tidak jatuh ke yang lebih lama', () async {
    atur(1, 'selesai', butir(1, 2));
    final baru = riwayat(dosen: 'Dosen Contoh A', tanggal: '2026-12-15', daftar: butir(3, 4));
    expect(await kesiapanPengajuanBaru(), {'selesai': 3, 'total': 4, 'dariBimbinganId': baru});

    riwayat(dosen: 'Dosen Contoh A', tanggal: '2026-12-15', jam: '11.00', daftar: []);
    db.execute('DELETE FROM bimbingan WHERE nim = ? AND status = ?', ['0000000000', 'diajukan']);
    db.execute('UPDATE slot SET terisi = 0 WHERE id = 2');
    expect(await kesiapanPengajuanBaru(), isNull);
  });

  test('SCRUM-16 bimbingan selesai di slot yang lebih akhir tidak dihitung', () async {
    riwayat(dosen: 'Dosen Contoh A', tanggal: '2026-12-20');
    expect(await kesiapanPengajuanBaru(), isNull);
  });

  test('SCRUM-16 riwayat menghitung terhadap bimbingan sebelumnya masing-masing', () async {
    atur(1, 'selesai', butir(1, 2));
    final kedua = riwayat(dosen: 'Dosen Contoh A', tanggal: '2026-12-15', daftar: butir(0, 3));
    final ketiga = riwayat(dosen: 'Dosen Contoh A', tanggal: '2026-12-16');
    expect(await kesiapan(1), isNull);
    expect(await kesiapan(kedua), {'selesai': 1, 'total': 2, 'dariBimbinganId': 1});
    expect(await kesiapan(ketiga), {'selesai': 0, 'total': 3, 'dariBimbinganId': kedua});
  });

  test('SCRUM-16 dihitung ulang setiap dibaca: centang langsung terlihat', () async {
    atur(1, 'selesai', butir(0, 2));
    final baru = riwayat(dosen: 'Dosen Contoh A', tanggal: '2026-12-21', status: 'diajukan');
    expect((await kesiapan(baru) as Map)['selesai'], 0);
    final (status, _) = await kirimKe(db, 'PATCH', '/api/bimbingan/1', {
      'nim': '0000000000',
      'butir': 1,
      'selesai': true,
    });
    expect(status, 200);
    expect(await kesiapan(baru), {'selesai': 1, 'total': 2, 'dariBimbinganId': 1});
  });
}
