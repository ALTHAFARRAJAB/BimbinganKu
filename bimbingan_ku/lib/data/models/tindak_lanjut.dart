class TindakLanjut {
  const TindakLanjut({required this.teks, required this.selesai});

  factory TindakLanjut.fromJson(Map<String, dynamic> json) =>
      TindakLanjut(teks: json['teks'] as String, selesai: json['selesai'] as bool);

  final String teks;
  final bool selesai;

  Map<String, dynamic> toJson() => {'teks': teks, 'selesai': selesai};
}
