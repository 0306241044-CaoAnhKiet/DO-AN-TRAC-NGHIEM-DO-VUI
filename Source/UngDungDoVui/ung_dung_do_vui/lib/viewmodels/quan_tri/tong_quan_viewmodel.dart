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

  Map<String, dynamic>? tongQuan;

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

  Future<void> taiDuLieu({bool lamMoi = false}) async {
    if (dangTai && !lamMoi) return;

    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(_apiUrl)).timeout(_timeout);

      debugPrint('========== API TỔNG QUAN ==========');
      debugPrint('URL: $_apiUrl');
      debugPrint('STATUS CODE: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('===================================');

      final data = _kiemTraPhanHoi(response);

      final Map<String, dynamic> duLieu = Map<String, dynamic>.from(
        data['data'],
      );

      // Chuyển dữ liệu JSON thành các model thống kê.
      final taiKhoan = ThongKeNguoiDung.fromJson(duLieu);
      final chuDe = ThongKeChuDe.fromJson(duLieu);
      final cauHoi = ThongKeCauHoi.fromJson(duLieu);

      tongQuan = {
        'tongSoTaiKhoan': taiKhoan.tongSoTaiKhoan,
        'tongSoChuDe': chuDe.tongSoChuDe,
        'tongSoCauHoi': cauHoi.tongSoCauHoi,
      };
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
