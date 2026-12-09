import 'dart:convert';

import 'package:bimbingan_ku_api/permintaan.dart';
import 'package:bimbingan_ku_api/respons.dart';
import 'package:bimbingan_ku_api/validasi.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

// Tanpa saringan `dihapus`: riwayat tetap membawa data slot yang sudah dihapus.
const _pilih =
    'SELECT b.*, s.dosen, s.tanggal, s.jamMulai, s.jamSelesai, s.lokasi '
    'FROM bimbingan b JOIN slot s ON s.id = b.slotId';

void pasangRuteBimbingan(Router app, Database db) {
  app.get('/api/bimbingan', (Request req) {
    final kueri = req.url.queryParameters;
    final baris = db.select(
      '$_pilih WHERE (?1 = \'\' OR b.mahasiswa = ?1) AND (?2 = \'\' OR s.dosen = ?2) '
      'AND (?3 = \'\' OR b.status = ?3) ORDER BY s.tanggal, s.jamMulai, b.id',
      [kueri['mahasiswa'] ?? '', kueri['dosen'] ?? '', kueri['status'] ?? ''],
    );
    return sukses([for (final b in baris) _bimbingan(db, b)]);
  });

  app.post('/api/bimbingan', (Request req) => _ajukan(db, req));
  app.patch('/api/bimbingan/<id|[0-9]+>', (Request req, String id) async {
    final isi = await bacaObjek(req);
    if (isi == null) return gagal(400, 'Isi harus berupa objek JSON');
    final centang = isi.containsKey('butir') && !isi.containsKey('status');
    return centang ? _centang(db, isi, id) : _ubahStatus(db, isi, id);
  });
}

/// Tidak ada `await` antara cek slot dan penulisan, jadi satu slot tidak bisa terisi dua kali.
Future<Response> _ajukan(Database db, Request req) async {
  final isi = await bacaObjek(req);
  if (isi == null) return gagal(400, 'Isi harus berupa objek JSON');
  final salah = validasiBimbingan(isi);
  if (salah.isNotEmpty) return gagal(400, 'Data pengajuan tidak valid', detail: salah);

  final slotId = isi['slotId'] as int;
  final slot = db.select('SELECT terisi FROM slot WHERE id = ? AND dihapus = 0', [slotId]);
  if (slot.isEmpty) return gagal(404, 'Slot tidak ditemukan');
  if (slot.first['terisi'] == 1) return gagal(409, 'Slot sudah terisi');

  final tautan = (isi['tautanDokumen'] as String?)?.trim() ?? '';
  final waktu = DateTime.now().toUtc().toIso8601String();
  final int id;
  db.execute('BEGIN');
  try {
    db.execute(
      'INSERT INTO bimbingan (slotId, mahasiswa, nim, topik, tautanDokumen, dibuat, diubah) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        slotId,
        (isi['mahasiswa'] as String).trim(),
        (isi['nim'] as String).trim(),
        (isi['topik'] as String).trim(),
        tautan.isEmpty ? null : tautan,
        waktu,
        waktu,
      ],
    );
    id = db.lastInsertRowId;
    db.execute('UPDATE slot SET terisi = 1 WHERE id = ?', [slotId]);
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
  return sukses(_bimbingan(db, db.select('$_pilih WHERE b.id = ?', [id]).first), status: 201);
}

// Kedua PATCH berjalan tanpa `await` sejak cek sampai tulis, jadi perubahan tidak saling menimpa.
// shortcut: identitas (dosen atau nim) diambil dari isi permintaan, ganti dengan token pada P14.
Response _ubahStatus(Database db, Map<String, dynamic> isi, String id) {
  final salah = validasiPerubahan(isi);
  if (salah.isNotEmpty) return gagal(400, 'Perubahan status tidak valid', detail: salah);

  final lama = _cariBimbingan(db, id);
  if (lama == null) return gagal(404, 'Pengajuan tidak ditemukan');
  final status = isi['status'] as String;
  if (!_pelakuCocok(isi, lama, [fieldPelaku(status)])) return _bukanPihakTerkait();
  if (lama['status'] != statusAsal[status]) {
    return gagal(400, 'Pengajuan berstatus ${lama['status']} tidak bisa menjadi $status');
  }

  final tindakLanjut = status == 'selesai'
      ? jsonEncode([
          for (final teks in (isi['tindakLanjut'] as List?) ?? const [])
            {'teks': (teks as String).trim(), 'selesai': false},
        ])
      : lama['tindakLanjut'];
  db.execute('BEGIN');
  try {
    db.execute(
      'UPDATE bimbingan SET status = ?, alasanTolak = ?, catatan = ?, tindakLanjut = ?, '
      'diubah = ? WHERE id = ?',
      [
        status,
        status == 'ditolak' ? (isi['alasanTolak'] as String).trim() : null,
        status == 'selesai' ? (isi['catatan'] as String).trim() : null,
        tindakLanjut,
        DateTime.now().toUtc().toIso8601String(),
        lama['id'],
      ],
    );
    // Selesai tetap terisi: waktu slot sudah terpakai.
    if (status == 'ditolak' || status == 'dibatalkan') {
      db.execute('UPDATE slot SET terisi = 0 WHERE id = ?', [lama['slotId']]);
    }
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
  return sukses(_bimbingan(db, _cariBimbingan(db, id)!));
}

Response _centang(Database db, Map<String, dynamic> isi, String id) {
  final salah = validasiCentang(isi);
  if (salah.isNotEmpty) return gagal(400, 'Centang tidak valid', detail: salah);

  final lama = _cariBimbingan(db, id);
  if (lama == null) return gagal(404, 'Pengajuan tidak ditemukan');
  if (!_pelakuCocok(isi, lama, ['nim', 'dosen'])) return _bukanPihakTerkait();
  if (lama['status'] != 'selesai') {
    return gagal(400, 'Tindak lanjut hanya bisa dicentang setelah bimbingan selesai');
  }

  final daftar = jsonDecode(lama['tindakLanjut'] as String) as List;
  final butir = isi['butir'] as int;
  if (butir >= daftar.length) {
    return gagal(400, 'Centang tidak valid', detail: {'butir': 'Tidak ada butir itu'});
  }
  (daftar[butir] as Map<String, dynamic>)['selesai'] = isi['selesai'];
  db.execute('UPDATE bimbingan SET tindakLanjut = ?, diubah = ? WHERE id = ?', [
    jsonEncode(daftar),
    DateTime.now().toUtc().toIso8601String(),
    lama['id'],
  ]);
  return sukses(_bimbingan(db, _cariBimbingan(db, id)!));
}

Row? _cariBimbingan(Database db, String id) {
  final baris = db.select('$_pilih WHERE b.id = ?', [int.tryParse(id)]);
  return baris.isEmpty ? null : baris.first;
}

/// Setiap field identitas yang dikirim harus sama dengan data pengajuan.
bool _pelakuCocok(Map<String, dynamic> isi, Row lama, List<String> field) => [
  for (final f in field)
    if (isi.containsKey(f)) (isi[f] as String).trim() == lama[f],
].every((cocok) => cocok);

Response _bukanPihakTerkait() =>
    gagal(403, 'Hanya dosen pemilik slot atau mahasiswa pengaju yang berhak');

/// Progres tindak lanjut bimbingan selesai terbaru (sebelum [b]) antara mahasiswa dan dosen sama.
/// Dihitung setiap dibaca, tidak disimpan. Null jika belum ada atau tanpa tindak lanjut.
Map<String, Object?>? _kesiapan(Database db, Row b) {
  final sebelum = db.select(
    'SELECT p.id, p.tindakLanjut FROM bimbingan p JOIN slot ps ON ps.id = p.slotId '
    'WHERE p.status = \'selesai\' AND p.nim = ? AND ps.dosen = ? '
    'AND (ps.tanggal, ps.jamMulai, p.id) < (?, ?, ?) '
    'ORDER BY ps.tanggal DESC, ps.jamMulai DESC, p.id DESC LIMIT 1',
    [b['nim'], b['dosen'], b['tanggal'], b['jamMulai'], b['id']],
  );
  if (sebelum.isEmpty) return null;
  final butir = jsonDecode(sebelum.first['tindakLanjut'] as String) as List;
  if (butir.isEmpty) return null;
  return {
    'selesai': butir.where((x) => (x as Map)['selesai'] == true).length,
    'total': butir.length,
    'dariBimbinganId': sebelum.first['id'],
  };
}

Map<String, Object?> _bimbingan(Database db, Row b) => {
  'id': b['id'],
  'slotId': b['slotId'],
  'slot': {
    for (final kolom in ['tanggal', 'jamMulai', 'jamSelesai', 'lokasi']) kolom: b[kolom],
  },
  for (final kolom in ['mahasiswa', 'nim', 'topik', 'tautanDokumen', 'status']) kolom: b[kolom],
  'alasanTolak': b['alasanTolak'],
  'catatan': b['catatan'],
  'tindakLanjut': jsonDecode(b['tindakLanjut'] as String),
  'dibuat': b['dibuat'],
  'diubah': b['diubah'],
  'kesiapan': _kesiapan(db, b),
};
