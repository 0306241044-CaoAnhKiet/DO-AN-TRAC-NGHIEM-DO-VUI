
  String kiemTraMatKhau({
    required String matKhauMoi,
    required String xacNhanMatKhau,
  }) {
    if (matKhauMoi.isEmpty || xacNhanMatKhau.isEmpty) {
      return 'Vui lòng nhập đầy đủ thông tin';
    }

    if (matKhauMoi.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }

    if (matKhauMoi != xacNhanMatKhau) {
      return 'Mật khẩu xác nhận không khớp';
    }

    return '';
  }

