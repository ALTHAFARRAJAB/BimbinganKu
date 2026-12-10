import 'package:flutter/material.dart';

class ChipStatus extends StatelessWidget {
  final String status;

  const ChipStatus({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final konfigurasi = _konfigurasiStatus(status.toLowerCase());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: konfigurasi.warnaLatar,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: konfigurasi.warnaBorder),
      ),
      child: Text(
        konfigurasi.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: konfigurasi.warnaTeks,
        ),
      ),
    );
  }

  _GayaStatus _konfigurasiStatus(String s) {
    switch (s) {
      case 'disetujui':
        return const _GayaStatus(
          label: 'Disetujui',
          warnaLatar: Color(0xFFECFDF5),
          warnaBorder: Color(0xFFA7F3D0),
          warnaTeks: Color(0xFF065F46),
        );
      case 'selesai':
        return const _GayaStatus(
          label: 'Selesai',
          warnaLatar: Color(0xFFEFF6FF),
          warnaBorder: Color(0xFFBFDBFE),
          warnaTeks: Color(0xFF1E40AF),
        );
      case 'ditolak':
        return const _GayaStatus(
          label: 'Ditolak',
          warnaLatar: Color(0xFFFEF2F2),
          warnaBorder: Color(0xFFFECACA),
          warnaTeks: Color(0xFF991B1B),
        );
      case 'dibatalkan':
        return const _GayaStatus(
          label: 'Dibatalkan',
          warnaLatar: Color(0xFFF3F4F6),
          warnaBorder: Color(0xFFD1D5DB),
          warnaTeks: Color(0xFF4B5563),
        );
      case 'diajukan':
      default:
        return const _GayaStatus(
          label: 'Diajukan',
          warnaLatar: Color(0xFFFFFBEB),
          warnaBorder: Color(0xFFFDE68A),
          warnaTeks: Color(0xFF92400E),
        );
    }
  }
}

class _GayaStatus {
  final String label;
  final Color warnaLatar;
  final Color warnaBorder;
  final Color warnaTeks;

  const _GayaStatus({
    required this.label,
    required this.warnaLatar,
    required this.warnaBorder,
    required this.warnaTeks,
  });
}
