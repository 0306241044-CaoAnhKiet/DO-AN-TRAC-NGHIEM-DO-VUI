import 'package:flutter/material.dart';

class MucChuDeKhamPha {
  final String id;
  final String tenChuDe;
  final String moTa;
  final String doKho; // 'Dễ', 'Trung Bình', 'Khó'
  final int soCauHoi;
  final int thoiGianPhut;
  final String nhomLoc; // 'Phổ biến', 'Mới nhất', 'Trí tuệ'
  final IconData icon;
  final List<Color> mauGradient;

  const MucChuDeKhamPha({
    required this.id,
    required this.tenChuDe,
    required this.moTa,
    required this.doKho,
    required this.soCauHoi,
    required this.thoiGianPhut,
    required this.nhomLoc,
    required this.icon,
    required this.mauGradient,
  });
}

class KhamPhaViewModel extends ChangeNotifier {
  KhamPhaViewModel._internal();

  static final KhamPhaViewModel instance = KhamPhaViewModel._internal();

  final List<String> danhSachBoLoc = [
    'Tất cả',
    'Phổ biến',
    'Mới nhất',
    'Trí tuệ',
  ];

  String boLocDangChon = 'Tất cả';
  String tuKhoaTimKiem = '';

  final Map<String, int> _soLanLamTheoId = {};
  final Map<String, int> _diemCaoNhatTheoId = {};

  final List<MucChuDeKhamPha> _tatCaChuDe = const [
    MucChuDeKhamPha(
      id: 'van_hoa_dan_gian',
      tenChuDe: 'VĂN HÓA DÂN GIAN',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Trung Bình',
      soCauHoi: 30,
      thoiGianPhut: 25,
      nhomLoc: 'Phổ biến',
      icon: Icons.festival_rounded,
      mauGradient: [Color(0xFFB45309), Color(0xFF78350F)],
    ),
    MucChuDeKhamPha(
      id: 'khoa_hoc',
      tenChuDe: 'KHOA HỌC & VŨ TRỤ',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Khó',
      soCauHoi: 30,
      thoiGianPhut: 25,
      nhomLoc: 'Trí tuệ',
      icon: Icons.rocket_launch_rounded,
      mauGradient: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    ),
    MucChuDeKhamPha(
      id: 'am_thuc',
      tenChuDe: 'ẨM THỰC & MÓN ĂN',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Dễ',
      soCauHoi: 30,
      thoiGianPhut: 25,
      nhomLoc: 'Phổ biến',
      icon: Icons.ramen_dining_rounded,
      mauGradient: [Color(0xFF15803D), Color(0xFF22C55E)],
    ),
    MucChuDeKhamPha(
      id: 'lich_su',
      tenChuDe: 'LỊCH SỬ & ĐỊA LÝ',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Khó',
      soCauHoi: 30,
      thoiGianPhut: 25,
      nhomLoc: 'Mới nhất',
      icon: Icons.account_balance_rounded,
      mauGradient: [Color(0xFF92400E), Color(0xFFD97706)],
    ),
    MucChuDeKhamPha(
      id: 'am_nhac',
      tenChuDe: 'ÂM NHẠC & NGHỆ THUẬT',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Dễ',
      soCauHoi: 30,
      thoiGianPhut: 25,
      nhomLoc: 'Mới nhất',
      icon: Icons.music_note_rounded,
      mauGradient: [Color(0xFF6D28D9), Color(0xFF8B5CF6)],
    ),
  ];

  /// Trả về null nếu người dùng chưa làm bài nào
  MucChuDeKhamPha? get goiYRieng {
    MucChuDeKhamPha? chuDeTotNhat;
    int maxTrongSo = 0;

    for (final cd in _tatCaChuDe) {
      final soLan = _soLanLamTheoId[cd.id] ?? 0;
      final diemCao = _diemCaoNhatTheoId[cd.id] ?? 0;
      if (soLan > 0) {
        final trongSo = (soLan * 100) + diemCao;
        if (trongSo > maxTrongSo) {
          maxTrongSo = trongSo;
          chuDeTotNhat = cd;
        }
      }
    }
    return chuDeTotNhat;
  }

  String moTaThanhTichGoiY(String chuDeId) {
    final soLan = _soLanLamTheoId[chuDeId] ?? 0;
    final diemCao = _diemCaoNhatTheoId[chuDeId] ?? 0;
    return 'Đã làm $soLan lần • Điểm cao nhất: $diemCao điểm';
  }

  List<MucChuDeKhamPha> get danhSachHienThi {
    return _tatCaChuDe.where((item) {
      final khopBoLoc =
          boLocDangChon == 'Tất cả' || item.nhomLoc == boLocDangChon;
      final tuKhoa = tuKhoaTimKiem.trim().toLowerCase();
      final khopTuKhoa = tuKhoa.isEmpty ||
          item.tenChuDe.toLowerCase().contains(tuKhoa) ||
          item.moTa.toLowerCase().contains(tuKhoa);
      return khopBoLoc && khopTuKhoa;
    }).toList();
  }

  void ghiNhanThanhTich({
    required String tenChuDe,
    required int diemDatDuoc,
  }) {
    final tenChuan = tenChuDe.trim().toUpperCase();
    final chuDeKhop = _tatCaChuDe.firstWhere(
      (cd) =>
          cd.tenChuDe.toUpperCase() == tenChuan ||
          cd.tenChuDe.toUpperCase().contains(tenChuan),
      orElse: () => _tatCaChuDe.first,
    );

    _soLanLamTheoId[chuDeKhop.id] = (_soLanLamTheoId[chuDeKhop.id] ?? 0) + 1;
    final diemCu = _diemCaoNhatTheoId[chuDeKhop.id] ?? 0;
    if (diemDatDuoc > diemCu) {
      _diemCaoNhatTheoId[chuDeKhop.id] = diemDatDuoc;
    }
    notifyListeners();
  }

  void chonBoLoc(String boLoc) {
    if (boLocDangChon == boLoc) return;
    boLocDangChon = boLoc;
    notifyListeners();
  }

  void capNhatTimKiem(String giaTri) {
    tuKhoaTimKiem = giaTri;
    notifyListeners();
  }
}