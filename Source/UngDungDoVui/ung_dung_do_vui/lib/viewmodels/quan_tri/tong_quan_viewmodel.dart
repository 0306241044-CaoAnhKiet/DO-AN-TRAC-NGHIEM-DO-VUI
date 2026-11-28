import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../models/nguoi_dung.dart';
import '../../../models/chu_de.dart';
import '../../../models/cau_hoi.dart';

class TongQuanViewModel extends ChangeNotifier {
  static const Duration _timeout = Duration(seconds: 30);

 String get _apiUrl => '${ApiConfig.baseUrl}/tong-quan';
 String _apiHoSoUrl(int maAdmin) =>
      '${ApiConfig.baseUrl}/nguoi-dung/ho-so/$maAdmin';
  Map<String, dynamic>? tongQuan;
  String tenAdmin = 'Quản trị viên';
  bool dangTai = false;
  String? loi;

  // Đọc dữ liệu trả về từ Backend.
  Map<String, dynamic> _docPhanHoi(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return {};
    }

    final String body = utf8.decode(response.bodyBytes);
    final dynamic decoded = jsonDecode(body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Dữ liệu Backend trả về không hợp lệ.');
    }

    return decoded;
  }

  // Kiểm tra phản hồi API.
  Map<String, dynamic> _kiemTraPhanHoi(http.Response response) {
    final data = _docPhanHoi(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(data['message'] ?? 'Không thể tải dữ liệu tổng quan.');
    }

    return data;
  }

  // =====================================================
  // TẢI DỮ LIỆU TỔNG QUAN
  // =====================================================

  Future<void> taiDuLieu({required int maAdmin, bool lamMoi = false}) async {
    if (dangTai && !lamMoi) return;

    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      // Gọi song song 2 API: tổng quan và hồ sơ admin
      final responses = await Future.wait([
        http.get(Uri.parse(_apiUrl)).timeout(_timeout),
        http.get(Uri.parse(_apiHoSoUrl(maAdmin))).timeout(_timeout),
      ]);

      // 1. Xử lý dữ liệu tổng quan
      final dataTongQuan = _kiemTraPhanHoi(responses[0]);
      final Map<String, dynamic> duLieu = Map<String, dynamic>.from(
        dataTongQuan['data'],
      );

      final taiKhoan = ThongKeNguoiDung.fromJson(duLieu);
      final chuDe = ThongKeChuDe.fromJson(duLieu);
      final cauHoi = ThongKeCauHoi.fromJson(duLieu);

      tongQuan = {
        'tongSoTaiKhoan': taiKhoan.tongSoTaiKhoan,
        'tongSoChuDe': chuDe.tongSoChuDe,
        'tongSoCauHoi': cauHoi.tongSoCauHoi,
      };

      // 2. Xử lý tên admin (nếu lỗi hồ sơ thì vẫn giữ mặc định 'Quản trị viên')
      if (responses[1].statusCode >= 200 && responses[1].statusCode < 300) {
        final dataHoSo = _docPhanHoi(responses[1]);
        if (dataHoSo['success'] == true && dataHoSo['data'] != null) {
          final admin = NguoiDung.fromJson(
            Map<String, dynamic>.from(dataHoSo['data']),
          );
          if (admin.tenHienThi.trim().isNotEmpty) {
            tenAdmin = admin.tenHienThi.trim();
          } else if (admin.tenTaiKhoan.trim().isNotEmpty) {
            tenAdmin = admin.tenTaiKhoan.trim();
          }
        }
      }
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  // =====================================================
  // CÁC GIÁ TRỊ THỐNG KÊ
  // =====================================================

  int get tongSoTaiKhoan =>
      int.tryParse(tongQuan?['tongSoTaiKhoan']?.toString() ?? '') ?? 0;

  int get tongSoChuDe =>
      int.tryParse(tongQuan?['tongSoChuDe']?.toString() ?? '') ?? 0;

  int get tongSoCauHoi =>
      int.tryParse(tongQuan?['tongSoCauHoi']?.toString() ?? '') ?? 0;
}
