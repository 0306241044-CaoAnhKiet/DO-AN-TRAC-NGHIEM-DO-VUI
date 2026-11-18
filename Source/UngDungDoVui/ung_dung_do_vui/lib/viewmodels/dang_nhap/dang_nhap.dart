
import 'package:flutter/material.dart';

class DangNhapViewModel extends ChangeNotifier {
  String? loi;

  // Kiểm tra thông tin đăng nhập
  bool dangNhap(String taiKhoan, String matKhau) {
    if (taiKhoan.trim().isEmpty || matKhau.isEmpty) {
      loi = 'Vui lòng nhập đầy đủ tài khoản và mật khẩu!';
      notifyListeners();
      return false;
    }

    loi = null;

    // TODO: Gọi API đăng nhập.

    return true;
  }
}
