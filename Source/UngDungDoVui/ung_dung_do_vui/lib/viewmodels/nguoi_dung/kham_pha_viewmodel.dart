import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MucChuDeKhamPha {
  final String id;
  final String tenChuDe;
  final String moTa;
  final String doKho; // 'Dễ', 'Trung Bình', 'Khó'
  final int soCauHoi;
  final int thoiGianPhut;
  final String nhomLoc;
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
  KhamPhaViewModel._internal() {
    taiDanhSachChuDe();
  }

  static final KhamPhaViewModel instance = KhamPhaViewModel._internal();

  static const String _apiUrl = 'http://localhost:3000/api/chu-de';

  String boLocDangChon = 'Tất cả';
  String tuKhoaTimKiem = '';
  bool dangTai = false;
  String? loiKetNoi;

  final Map<String, int> _soLanLamTheoId = {};
  final Map<String, int> _diemCaoNhatTheoId = {};

  List<MucChuDeKhamPha> _tatCaChuDe = [];

  /// Thanh chọn ngang hiển thị 'Tất cả' + tên các chủ đề lấy từ database
  List<String> get danhSachBoLoc {
    final tenCacChuDe = _tatCaChuDe.map((cd) => cd.tenChuDe).toSet().toList();
    return ['Tất cả', ...tenCacChuDe];
  }

  Future<void> taiDanhSachChuDe() async {
    dangTai = true;
    loiKetNoi = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonBody = jsonDecode(response.body);
        if (jsonBody['success'] == true && jsonBody['data'] != null) {
          final List<dynamic> danhSachJson = jsonBody['data'];
          _tatCaChuDe = danhSachJson
              .map((item) => _chuyenDoiTuJson(item as Map<String, dynamic>))
              .toList();

          if (!danhSachBoLoc.contains(boLocDangChon)) {
            boLocDangChon = 'Tất cả';
          }
        } else {
          loiKetNoi = jsonBody['message'] ?? 'Không đọc được dữ liệu chủ đề';
        }
      } else {
        loiKetNoi = 'Lỗi máy chủ (${response.statusCode})';
      }
    } catch (e) {
      loiKetNoi = 'Không thể kết nối tới Backend ($e)';
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  MucChuDeKhamPha _chuyenDoiTuJson(Map<String, dynamic> json) {
    final String id = (json['MaChuDe'] ?? '').toString();
    final String tenChuDe = (json['TenChuDe'] ?? 'Chủ đề').toString();
    final int soCauHoi = (json['SoCauHoi'] as num?)?.toInt() ?? 0;
    final String tenThuong = tenChuDe.toLowerCase();

    IconData icon = Icons.quiz_rounded;
    List<Color> mauGradient = const [Color(0xFF1D4ED8), Color(0xFF60A5FA)];
    String doKho = 'Trung Bình';

    if (tenThuong.contains('tin học') || tenThuong.contains('công nghệ')) {
      icon = Icons.computer_rounded;
      mauGradient = const [Color(0xFF0284C7), Color(0xFF38BDF8)];
      doKho = 'Trung Bình';
    } else if (tenThuong.contains('toán')) {
      icon = Icons.calculate_rounded;
      mauGradient = const [Color(0xFF7C3AED), Color(0xFFA78BFA)];
      doKho = 'Khó';
    } else if (tenThuong.contains('lịch sử')) {
      icon = Icons.account_balance_rounded;
      mauGradient = const [Color(0xFF92400E), Color(0xFFD97706)];
      doKho = 'Trung Bình';
    } else if (tenThuong.contains('địa lý')) {
      icon = Icons.public_rounded;
      mauGradient = const [Color(0xFF15803D), Color(0xFF22C55E)];
      doKho = 'Dễ';
    } else if (tenThuong.contains('khoa học')) {
      icon = Icons.science_rounded;
      mauGradient = const [Color(0xFF1E3A8A), Color(0xFF3B82F6)];
      doKho = 'Khó';
    } else if (tenThuong.contains('âm nhạc')) {
      icon = Icons.music_note_rounded;
      mauGradient = const [Color(0xFF6D28D9), Color(0xFF8B5CF6)];
      doKho = 'Dễ';
    }

    return MucChuDeKhamPha(
      id: id,
      tenChuDe: tenChuDe,
      moTa: 'Ngân hàng $soCauHoi câu hỏi trắc nghiệm chọn lọc',
      doKho: doKho,
      soCauHoi: soCauHoi,
      thoiGianPhut: 25,
      nhomLoc: tenChuDe,
      icon: icon,
      mauGradient: mauGradient,
    );
  }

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
          boLocDangChon == 'Tất cả' || item.tenChuDe == boLocDangChon;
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
    if (_tatCaChuDe.isEmpty) return;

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