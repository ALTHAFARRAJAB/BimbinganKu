class Slot {
  final int id;
  final String dosen;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String lokasi;
  final bool terisi;

  const Slot({
    required this.id,
    required this.dosen,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.lokasi,
    this.terisi = false,
  });

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      id: (json['id'] as num).toInt(),
      dosen: json['dosen']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      jamMulai: json['jamMulai']?.toString() ?? '',
      jamSelesai: json['jamSelesai']?.toString() ?? '',
      lokasi: json['lokasi']?.toString() ?? '',
      terisi: json['terisi'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dosen': dosen,
      'tanggal': tanggal,
      'jamMulai': jamMulai,
      'jamSelesai': jamSelesai,
      'lokasi': lokasi,
      'terisi': terisi,
    };
  }

  Slot copyWith({
    int? id,
    String? dosen,
    String? tanggal,
    String? jamMulai,
    String? jamSelesai,
    String? lokasi,
    bool? terisi,
  }) {
    return Slot(
      id: id ?? this.id,
      dosen: dosen ?? this.dosen,
      tanggal: tanggal ?? this.tanggal,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      lokasi: lokasi ?? this.lokasi,
      terisi: terisi ?? this.terisi,
    );
  }
}
