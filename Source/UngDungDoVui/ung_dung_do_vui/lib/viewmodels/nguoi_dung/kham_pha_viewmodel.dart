import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class MucChuDeKhamPha {
  final String id;
  final String tenChuDe;
  final String moTa;
  final String doKho;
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

  factory MucChuDeKhamPha.fromJson(Map<String, dynamic> json) {
    final ten =
        (json['TenChuDe'] ??
                json['tenChuDe'] ??
                json['TenChuDeKhamPha'] ??
                json['ten_chu_de'] ??
                'Chủ đề chưa có tên')
            .toString();

    final id =
        (json['MaChuDe'] ??
                json['maChuDe'] ??
                json['id'] ??
                json['Id'] ??
                json['ID'] ??
                '')
            .toString();

    final doKho =
        (json['DoKho'] ?? json['doKho'] ?? json['do_kho'] ?? 'Trung Bình')
            .toString();

    final nhomLoc =
        (json['NhomLoc'] ?? json['nhomLoc'] ?? json['nhom_loc'] ?? 'Phổ biến')
            .toString();

    return MucChuDeKhamPha(
      id: id,
      tenChuDe: ten,
      moTa:
          (json['MoTa'] ??
                  json['moTa'] ??
                  json['mo_ta'] ??
                  'Chủ đề trắc nghiệm')
              .toString(),
      doKho: doKho,
      soCauHoi: _toInt(
        json['SoCauHoi'] ?? json['soCauHoi'] ?? json['so_cau_hoi'],
        30,
      ),
      thoiGianPhut: _toInt(
        json['ThoiGianPhut'] ??
            json['thoiGianPhut'] ??
            json['ThoiGian'] ??
            json['thoiGian'],
        25,
      ),
      nhomLoc: nhomLoc,
      icon: _layIcon(ten),
      mauGradient: _layMau(ten),
    );
  }

  static int _toInt(dynamic value, int macDinh) {
    if (value == null) return macDinh;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? macDinh;
  }

  static IconData _layIcon(String ten) {
    final t = ten.toLowerCase();

    if (t.contains('văn hóa') || t.contains('dân gian')) {
      return Icons.festival_rounded;
    }
    if (t.contains('khoa học') || t.contains('vũ trụ')) {
      return Icons.rocket_launch_rounded;
    }
    if (t.contains('ẩm thực') || t.contains('món ăn')) {
      return Icons.ramen_dining_rounded;
    }
    if (t.contains('lịch sử') || t.contains('địa lý')) {
      return Icons.account_balance_rounded;
    }
    if (t.contains('âm nhạc') || t.contains('nghệ thuật')) {
      return Icons.music_note_rounded;
    }

    return Icons.quiz_rounded;
  }

  static List<Color> _layMau(String ten) {
    final t = ten.toLowerCase();

    if (t.contains('văn hóa')) {
      return const [Color(0xFFB45309), Color(0xFF78350F)];
    }
    if (t.contains('khoa học')) {
      return const [Color(0xFF1E3A8A), Color(0xFF3B82F6)];
    }
    if (t.contains('ẩm thực')) {
      return const [Color(0xFF15803D), Color(0xFF22C55E)];
    }
    if (t.contains('lịch sử')) {
      return const [Color(0xFF92400E), Color(0xFFD97706)];
    }
    if (t.contains('âm nhạc')) {
      return const [Color(0xFF6D28D9), Color(0xFF8B5CF6)];
    }

    return const [Color(0xFF2563EB), Color(0xFF7C3AED)];
  }
}

class KhamPhaViewModel extends ChangeNotifier {
  KhamPhaViewModel._internal();

  static final KhamPhaViewModel instance = KhamPhaViewModel._internal();

  // API backend.
  // Android Emulator: 10.0.2.2
  // Điện thoại thật: thay bằng IP LAN của máy tính chạy backend.
  static String get baseUrl => ApiConfig.baseUrl;

  bool _dangTai = false;
  String? _loiKetNoi;

  bool get dangTai => _dangTai;
  String? get loiKetNoi => _loiKetNoi;

  // Tự động lấy tên chủ đề từ dữ liệu SQL.
  List<String> get danhSachBoLoc {
    final danhSachTen = _tatCaChuDe
        .map((chuDe) => chuDe.tenChuDe.trim())
        .where((ten) => ten.isNotEmpty)
        .toSet()
        .toList();

    return ['Tất cả', ...danhSachTen];
  }

  String boLocDangChon = 'Tất cả';
  String tuKhoaTimKiem = '';

  final List<MucChuDeKhamPha> _tatCaChuDe = [];

  List<MucChuDeKhamPha> get danhSachChuDe => List.unmodifiable(_tatCaChuDe);

  final Map<String, int> _soLanLamTheoId = {};
  final Map<String, int> _diemCaoNhatTheoId = {};

  // Gọi API lấy danh sách chủ đề.
  Future<void> taiDanhSachChuDe() async {
    if (_dangTai) return;

    _dangTai = true;
    _loiKetNoi = null;
    notifyListeners();

    try {
      final uri = Uri.parse('$baseUrl/api/chu-de');

      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Server trả về mã lỗi ${response.statusCode}');
      }

      final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));

      // Hỗ trợ API trả về List trực tiếp hoặc object chứa dữ liệu.
      dynamic data = decoded;

      if (decoded is Map<String, dynamic>) {
        data =
            decoded['data'] ??
            decoded['chuDe'] ??
            decoded['danhSachChuDe'] ??
            decoded['result'] ??
            decoded['results'];
      }

      if (data is! List) {
        throw const FormatException(
          'Dữ liệu API chủ đề không đúng định dạng List.',
        );
      }

      final danhSachMoi = data.map((item) {
        if (item is! Map) {
          throw const FormatException('Một chủ đề không đúng định dạng JSON.');
        }

        return MucChuDeKhamPha.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      _tatCaChuDe
        ..clear()
        ..addAll(danhSachMoi);

      _loiKetNoi = null;
    } catch (e) {
      _loiKetNoi = 'Không thể tải danh sách chủ đề: $e';
    } finally {
      _dangTai = false;
      notifyListeners();
    }
  }

  // Gợi ý chủ đề dựa trên thành tích.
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

  // Danh sách chủ đề sau khi tìm kiếm và lọc.
  List<MucChuDeKhamPha> get danhSachHienThi {
    return _tatCaChuDe.where((item) {
      // Lọc theo tên chủ đề được chọn.
      final khopBoLoc =
          boLocDangChon == 'Tất cả' || item.tenChuDe.trim() == boLocDangChon;

      // Tìm kiếm theo tên và mô tả.
      final tuKhoa = tuKhoaTimKiem.trim().toLowerCase();

      final khopTuKhoa =
          tuKhoa.isEmpty ||
          item.tenChuDe.toLowerCase().contains(tuKhoa) ||
          item.moTa.toLowerCase().contains(tuKhoa);

      return khopBoLoc && khopTuKhoa;
    }).toList();
  }

  // Ghi nhận thành tích sau khi hoàn thành bài thi.
  void ghiNhanThanhTich({required String tenChuDe, required int diemDatDuoc}) {
    if (_tatCaChuDe.isEmpty) return;

    final tenChuan = tenChuDe.trim().toLowerCase();

    MucChuDeKhamPha? chuDeKhop;

    for (final cd in _tatCaChuDe) {
      if (cd.id.toLowerCase() == tenChuan ||
          cd.tenChuDe.trim().toLowerCase() == tenChuan) {
        chuDeKhop = cd;
        break;
      }
    }

    if (chuDeKhop == null) return;

    final id = chuDeKhop.id;

    _soLanLamTheoId[id] = (_soLanLamTheoId[id] ?? 0) + 1;

    final diemCu = _diemCaoNhatTheoId[id] ?? 0;

    if (diemDatDuoc > diemCu) {
      _diemCaoNhatTheoId[id] = diemDatDuoc;
    }

    notifyListeners();
  }

  void chonBoLoc(String boLoc) {
    if (!danhSachBoLoc.contains(boLoc)) return;

    if (boLocDangChon == boLoc) return;

    boLocDangChon = boLoc;
    notifyListeners();
  }

  void capNhatTimKiem(String giaTri) {
    tuKhoaTimKiem = giaTri;
    notifyListeners();
  }
}
