import 'package:bimbingan_ku/data/models/tindak_lanjut.dart';

class InfoKesiapan {
  final int selesai;
  final int total;
  final int dariBimbinganId;

  const InfoKesiapan({
    required this.selesai,
    required this.total,
    required this.dariBimbinganId,
  });

  factory InfoKesiapan.fromJson(Map<String, dynamic> json) {
    return InfoKesiapan(
      selesai: (json['selesai'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      dariBimbinganId: (json['dariBimbinganId'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'selesai': selesai,
      'total': total,
      'dariBimbinganId': dariBimbinganId,
    };
  }
}

class Bimbingan {
  final int id;
  final int slotId;
  final String mahasiswa;
  final String nim;
  final String dosen;
  final String tanggal;
  final String jam;
  final String lokasi;
  final String topik;
  final String? tautanDokumen;
  final String status; // diajukan, disetujui, ditolak, selesai, dibatalkan
  final String? alasanTolak;
  final String? catatan;
  final List<TindakLanjut> tindakLanjut;
  final InfoKesiapan? kesiapan;
  final String? dibuat;
  final String? diubah;

  const Bimbingan({
    required this.id,
    required this.slotId,
    required this.mahasiswa,
    required this.nim,
    required this.dosen,
    required this.tanggal,
    required this.jam,
    required this.lokasi,
    required this.topik,
    this.tautanDokumen,
    required this.status,
    this.alasanTolak,
    this.catatan,
    this.tindakLanjut = const [],
    this.kesiapan,
    this.dibuat,
    this.diubah,
  });

  factory Bimbingan.fromJson(Map<String, dynamic> json) {
    final listTl = (json['tindakLanjut'] as List<dynamic>? ?? [])
        .map((e) => TindakLanjut.fromJson(e as Map<String, dynamic>))
        .toList();

    return Bimbingan(
      id: (json['id'] as num).toInt(),
      slotId: (json['slotId'] as num?)?.toInt() ?? 0,
      mahasiswa: json['mahasiswa']?.toString() ?? '',
      nim: json['nim']?.toString() ?? '',
      dosen: json['dosen']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      jam: json['jam']?.toString() ?? '',
      lokasi: json['lokasi']?.toString() ?? '',
      topik: json['topik']?.toString() ?? '',
      tautanDokumen: json['tautanDokumen']?.toString(),
      status: json['status']?.toString() ?? 'diajukan',
      alasanTolak: json['alasanTolak']?.toString(),
      catatan: json['catatan']?.toString(),
      tindakLanjut: listTl,
      kesiapan: json['kesiapan'] is Map<String, dynamic>
          ? InfoKesiapan.fromJson(json['kesiapan'] as Map<String, dynamic>)
          : null,
      dibuat: json['dibuat']?.toString(),
      diubah: json['diubah']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slotId': slotId,
      'mahasiswa': mahasiswa,
      'nim': nim,
      'dosen': dosen,
      'tanggal': tanggal,
      'jam': jam,
      'lokasi': lokasi,
      'topik': topik,
      'tautanDokumen': tautanDokumen,
      'status': status,
      'alasanTolak': alasanTolak,
      'catatan': catatan,
      'tindakLanjut': tindakLanjut.map((e) => e.toJson()).toList(),
      'kesiapan': kesiapan?.toJson(),
      'dibuat': dibuat,
      'diubah': diubah,
    };
  }

  Bimbingan copyWith({
    String? status,
    String? alasanTolak,
    String? catatan,
    List<TindakLanjut>? tindakLanjut,
    InfoKesiapan? kesiapan,
  }) {
    return Bimbingan(
      id: id,
      slotId: slotId,
      mahasiswa: mahasiswa,
      nim: nim,
      dosen: dosen,
      tanggal: tanggal,
      jam: jam,
      lokasi: lokasi,
      topik: topik,
      tautanDokumen: tautanDokumen,
      status: status ?? this.status,
      alasanTolak: alasanTolak ?? this.alasanTolak,
      catatan: catatan ?? this.catatan,
      tindakLanjut: tindakLanjut ?? this.tindakLanjut,
      kesiapan: kesiapan ?? this.kesiapan,
      dibuat: dibuat,
      diubah: diubah,
    );
  }
}
