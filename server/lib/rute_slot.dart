import 'dart:convert';

import 'package:bimbingan_ku_api/respons.dart';
import 'package:bimbingan_ku_api/validasi.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

void pasangRuteSlot(Router app, Database db) {
  app.get('/api/slot', (Request req) {
    final dosen = req.url.queryParameters['dosen'] ?? '';
    final baris = db.select(
      'SELECT * FROM slot WHERE dihapus = 0 AND (? = \'\' OR dosen = ?) '
      'AND (? = 0 OR terisi = 0) ORDER BY tanggal, jamMulai, id',
      [dosen, dosen, req.url.queryParameters['terbuka'] == 'true' ? 1 : 0],
    );
    return sukses([for (final b in baris) _slot(b)]);
  });

  app.post('/api/slot', (Request req) => _simpan(db, req));
  app.put('/api/slot/<id|[0-9]+>', (Request req, String id) {
    final slot = _cariId(db, id);
    return slot == null ? _tidakAda() : _simpan(db, req, id: slot);
  });
  app.delete('/api/slot/<id|[0-9]+>', (Request req, String id) => _hapus(db, id));
}

Response _tidakAda() => gagal(404, 'Slot tidak ditemukan');

/// Id slot yang ada dan belum dihapus, atau null.
int? _cariId(Database db, String id) {
  final angka = int.tryParse(id);
  final ada = db.select('SELECT 1 FROM slot WHERE id = ? AND dihapus = 0', [angka]).isNotEmpty;
  return ada ? angka : null;
}

Response _hapus(Database db, String id) {
  final slot = _cariId(db, id);
  if (slot == null) return _tidakAda();
  final aktif = db.select(
    'SELECT 1 FROM bimbingan WHERE slotId = ? AND status IN (\'diajukan\', \'disetujui\')',
    [slot],
  );
  if (aktif.isNotEmpty) return gagal(409, 'Slot masih punya pengajuan aktif');
  db.execute('UPDATE slot SET dihapus = 1 WHERE id = ?', [slot]);
  return Response(204);
}

/// Membuka (tanpa [id]) atau mengubah slot. Tidak ada `await` antara cek bentrok dan penulisan.
Future<Response> _simpan(Database db, Request req, {int? id}) async {
  final Object? isi;
  try {
    isi = jsonDecode(await req.readAsString());
  } on FormatException {
    return gagal(400, 'Isi harus berupa JSON');
  }
  if (isi is! Map<String, dynamic>) return gagal(400, 'Isi harus berupa objek JSON');
  final salah = validasiSlot(isi);
  if (salah.isNotEmpty) return gagal(400, 'Data slot tidak valid', detail: salah);

  final nilai = [
    (isi['dosen'] as String).trim(),
    isi['tanggal'],
    isi['jamMulai'],
    isi['jamSelesai'],
    (isi['lokasi'] as String).trim(),
  ];
  final bentrok = db.select(
    'SELECT 1 FROM slot WHERE dosen = ? AND tanggal = ? AND jamMulai < ? AND jamSelesai > ? '
    'AND id IS NOT ? AND dihapus = 0',
    [nilai[0], nilai[1], nilai[3], nilai[2], id],
  );
  if (bentrok.isNotEmpty) return gagal(409, 'Waktu bentrok dengan slot lain milik dosen ini');

  final baris = id == null
      ? db.select(
          'INSERT INTO slot (dosen, tanggal, jamMulai, jamSelesai, lokasi) '
          'VALUES (?, ?, ?, ?, ?) RETURNING *',
          nilai,
        )
      : db.select(
          'UPDATE slot SET dosen = ?, tanggal = ?, jamMulai = ?, jamSelesai = ?, lokasi = ? '
          'WHERE id = ? AND dihapus = 0 RETURNING *',
          [...nilai, id],
        );
  // Slot bisa saja dihapus selagi isi permintaan masih dibaca.
  if (baris.isEmpty) return _tidakAda();
  return sukses(_slot(baris.first), status: id == null ? 201 : 200);
}

Map<String, Object?> _slot(Row baris) =>
    {...baris, 'terisi': baris['terisi'] == 1}..remove('dihapus');
