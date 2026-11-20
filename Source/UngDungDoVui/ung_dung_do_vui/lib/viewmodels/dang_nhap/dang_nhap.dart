import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DangNhapViewModel extends ChangeNotifier {
  String? loi;
  bool dangTai = false;

  String? token;
  Map<String, dynamic>? nguoiDung;

  Future<bool> dangNhap(String taiKhoan, String matKhau) async {
    if (taiKhoan.trim().isEmpty || matKhau.isEmpty) {
      loi = 'Vui lòng nhập đầy đủ tài khoản và mật khẩu!';
      notifyListeners();
      return false;
    }

    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      final response = await http.post(
        //Uri.parse('http://localhost:3000/api/auth/dang-nhap'),// chạy trên chorme
        Uri.parse('http://10.0.2.2:3000/api/auth/dang-nhap'), //chạy trên android ảo
        //Uri.parse('http://192.168.2.3:3000/api/auth/dang-nhap'), chạy khi biuld về điện thoại thật

        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'tenTaiKhoan': taiKhoan.trim(), 'matKhau': matKhau}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        token = data['data']['token'];
        nguoiDung = Map<String, dynamic>.from(data['data']['nguoiDung']);

        dangTai = false;
        notifyListeners();
        return true;
      }

      loi = data['message'] ?? 'Đăng nhập thất bại!';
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
