import 'package:flutter/material.dart';
import '../../models/chu_de.dart';

class ChuDeViewModel extends ChangeNotifier {
  ChuDeViewModel._internal();

  static final ChuDeViewModel instance = ChuDeViewModel._internal();

  final List<ChuDe> danhSachChuDe = [
    ChuDe(
      id: 'am_nhac',
      tenChuDe: 'Âm nhạc',
      icon: Icons.music_note_rounded,
      mauSac: const Color(0xFF1D6CE0),
    ),
    ChuDe(
      id: 'dia_ly',
      tenChuDe: 'Địa lý',
      icon: Icons.park_rounded,
      mauSac: const Color(0xFF10B981),
    ),
    ChuDe(
      id: 'khoa_hoc',
      tenChuDe: 'Khoa học',
      icon: Icons.science_rounded,
      mauSac: const Color(0xFF8B5CF6),
    ),
    ChuDe(
      id: 'lich_su',
      tenChuDe: 'Lịch sử',
      icon: Icons.account_balance_rounded,
      mauSac: const Color(0xFFF59E0B),
    ),
  ];
}