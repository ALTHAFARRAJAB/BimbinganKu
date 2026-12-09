class Slot {
  const Slot({
    required this.id,
    required this.dosen,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.lokasi,
    required this.terisi,
  });

  factory Slot.fromJson(Map<String, dynamic> json) => Slot(
    id: json['id'] as int,
    dosen: json['dosen'] as String,
    tanggal: json['tanggal'] as String,
    jamMulai: json['jamMulai'] as String,
    jamSelesai: json['jamSelesai'] as String,
    lokasi: json['lokasi'] as String,
    terisi: json['terisi'] as bool,
  );

  final int id;
  final String dosen;

  /// YYYY-MM-DD.
  final String tanggal;

  /// HH.mm.
  final String jamMulai;
  final String jamSelesai;
  final String lokasi;
  final bool terisi;

  Map<String, dynamic> toJson() => {
    'id': id,
    'dosen': dosen,
    'tanggal': tanggal,
    'jamMulai': jamMulai,
    'jamSelesai': jamSelesai,
    'lokasi': lokasi,
    'terisi': terisi,
  };
}
