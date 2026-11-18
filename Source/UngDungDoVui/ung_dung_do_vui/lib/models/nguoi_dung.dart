class NguoiDung {
  // Thông tin đăng nhập
  final int maNguoiDung;
  final String tenTaiKhoan;
  final String matKhau;

  // Thông tin người dùng
  final String id;
  final String hoTen;
  final String bacHang;

  // Thông tin thống kê
  int chuoiNgay;
  int xepHang;
  int tongDiem;

  NguoiDung({
    this.maNguoiDung = 0,
    this.tenTaiKhoan = '',
    this.matKhau = '',
    this.id = '',
    this.hoTen = '',
    this.bacHang = '',
    this.chuoiNgay = 0,
    this.xepHang = 12450,
    this.tongDiem = 40,
  });
}