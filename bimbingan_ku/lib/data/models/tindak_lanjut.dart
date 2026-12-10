class TindakLanjut {
  final String teks;
  final bool selesai;

  const TindakLanjut({
    required this.teks,
    this.selesai = false,
  });

  factory TindakLanjut.fromJson(Map<String, dynamic> json) {
    return TindakLanjut(
      teks: json['teks']?.toString() ?? '',
      selesai: json['selesai'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teks': teks,
      'selesai': selesai,
    };
  }

  TindakLanjut copyWith({
    String? teks,
    bool? selesai,
  }) {
    return TindakLanjut(
      teks: teks ?? this.teks,
      selesai: selesai ?? this.selesai,
    );
  }
}
