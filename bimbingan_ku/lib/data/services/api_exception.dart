class ApiException implements Exception {
  final int statusCode;
  final String pesan;
  final Map<String, dynamic>? detail;

  const ApiException({
    required this.statusCode,
    required this.pesan,
    this.detail,
  });

  bool get isBentrok => statusCode == 409;
  bool get isStatusTidakSah => statusCode == 400;

  @override
  String toString() => 'ApiException($statusCode): $pesan';
}
