import 'package:flutter/material.dart';

class QuenMatKhauViewModel extends ChangeNotifier {
  String? loi;

  // Kiểm tra số điện thoại trước khi gửi OTP
  bool guiMa(String soDienThoai) {
    if (soDienThoai.trim().isEmpty) {
      loi = 'Vui lòng nhập số điện thoại!';
      notifyListeners();
      return false;
    }

    loi = null;

    // TODO: Gọi API gửi mã OTP.

    return true;
  }

  // Kiểm tra thông tin và xác nhận đổi mật khẩu
  bool xacNhan(
    String soDienThoai,
    String otp,
    String matKhauMoi,
    String xacNhanMatKhau,
  ) {
    if (soDienThoai.trim().isEmpty ||
        otp.trim().isEmpty ||
        matKhauMoi.isEmpty ||
        xacNhanMatKhau.isEmpty) {
      loi = 'Vui lòng nhập đầy đủ thông tin!';
      notifyListeners();
      return false;
    }

    if (matKhauMoi != xacNhanMatKhau) {
      loi = 'Mật khẩu xác nhận không khớp!';
      notifyListeners();
      return false;
    }

    loi = null;

    // TODO: Gọi API xác nhận OTP và đổi mật khẩu.

    return true;
  }
}
