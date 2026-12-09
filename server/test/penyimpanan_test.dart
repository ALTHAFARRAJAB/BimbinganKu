import 'dart:io';

import 'package:bimbingan_ku_api/penyimpanan.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

const seed = 'data/seed.json';

void main() {
  late Database db;
  setUp(() => db = bukaPenyimpanan(':memory:', seed: seed));
  tearDown(() => db.close());

  List<Object?> kolom(String tabel) =>
      db.select('PRAGMA table_info($tabel)').map((b) => b['name']).toList();

  int jumlah(Database d, String tabel) =>
      d.select('SELECT COUNT(*) AS n FROM $tabel').first['n'] as int;

  test('SCRUM-10 kolom tabel sesuai docs/kontrak.md Bagian 1, ditambah dihapus', () {
    expect(kolom('slot'), [
      'id', 'dosen', 'tanggal', 'jamMulai', 'jamSelesai', 'lokasi', 'terisi', 'dihapus', //
    ]);
    expect(kolom('bimbingan'), [
      'id', 'slotId', 'mahasiswa', 'nim', 'topik', 'tautanDokumen', 'status', //
      'alasanTolak', 'catatan', 'tindakLanjut', 'dibuat', 'diubah',
    ]);
  });

  test('SCRUM-10 seed mengisi kedua tabel, dan slot terisi punya pengajuan aktif', () {
    expect(jumlah(db, 'slot'), greaterThan(0));
    expect(jumlah(db, 'bimbingan'), greaterThan(0));
    final tidakCocok = db.select('''
      SELECT id FROM slot WHERE terisi != EXISTS (
        SELECT 1 FROM bimbingan WHERE slotId = slot.id AND status IN ('diajukan', 'disetujui'))
    ''');
    expect(tidakCocok, isEmpty);
  });

  test('SCRUM-10 membuka ulang basis data tidak menggandakan seed', () {
    final folder = Directory.systemTemp.createTempSync('bimbingan');
    addTearDown(() => folder.deleteSync(recursive: true));
    final jalur = p.join(folder.path, 'uji.db');

    final pertama = bukaPenyimpanan(jalur, seed: seed);
    final awal = jumlah(pertama, 'slot');
    pertama.close();
    final kedua = bukaPenyimpanan(jalur, seed: seed);
    addTearDown(kedua.close);

    expect(jumlah(kedua, 'slot'), awal);
  });

  test('SCRUM-10 status tak dikenal dan slotId tanpa slot ditolak basis data', () {
    expect(
      () => db.execute("UPDATE bimbingan SET status = 'ngawur'"),
      throwsA(isA<SqliteException>()),
    );
    expect(() => db.execute('UPDATE bimbingan SET slotId = 999'), throwsA(isA<SqliteException>()));
  });
}
