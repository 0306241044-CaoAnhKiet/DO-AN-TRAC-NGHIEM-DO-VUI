import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class DangKyViewModel extends ChangeNotifier {
  String? loi;
  bool dangTai = false;

  Future<bool> dangKy(
    String taiKhoan,
    String soDienThoai,
    String matKhau,
  ) async {
    if (taiKhoan.trim().isEmpty ||
        soDienThoai.trim().isEmpty ||
        matKhau.isEmpty) {
      loi = 'Vui lòng nhập đầy đủ thông tin!';
      notifyListeners();
      return false;
    }

    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/dang-ky'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tenTaiKhoan': taiKhoan.trim(),
          'sdt': soDienThoai.trim(),
          'matKhau': matKhau,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        loi = null;
        return true;
      }

      loi = data['message'] ?? 'Đăng ký thất bại!';
      return false;
    } catch (e) {
      loi = 'Không thể kết nối đến máy chủ!';
      return false;
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }
}
