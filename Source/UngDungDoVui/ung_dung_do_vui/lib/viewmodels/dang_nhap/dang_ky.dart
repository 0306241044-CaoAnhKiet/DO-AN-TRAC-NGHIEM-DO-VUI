
import 'package:flutter/material.dart';

class DangKyViewModel extends ChangeNotifier {
  String? loi;

  bool dangKy(
    String taiKhoan,
    String soDienThoai,
    String matKhau,
  ) {
    if (taiKhoan.trim().isEmpty ||
        soDienThoai.trim().isEmpty ||
        matKhau.isEmpty) {
      loi = 'Vui lòng nhập đầy đủ thông tin!';
      notifyListeners();
      return false;
    }

    loi = null;

    // TODO: Gọi API đăng ký tại đây.

    return true;
  }
}
