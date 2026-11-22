
class NguoiDung {
  // Thông tin người dùng
  final String id;
  final String hoTen;
  final String bacHang;

  // Thông tin thống kê
  int chuoiNgay;
  int xepHang;
  int tongDiem;

  // Thông tin đăng nhập
  final int maNguoiDung;
  final String tenTaiKhoan;
  final String matKhau;

  NguoiDung({
    this.id = '',
    this.hoTen = '',
    this.bacHang = '',
    this.chuoiNgay = 0,
    this.xepHang = 12450,
    this.tongDiem = 40,
    this.maNguoiDung = 0,
    this.tenTaiKhoan = '',
    this.matKhau = '',
  });
}
