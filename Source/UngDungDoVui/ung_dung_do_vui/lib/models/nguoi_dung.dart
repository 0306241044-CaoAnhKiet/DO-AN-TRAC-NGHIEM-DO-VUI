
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

class NguoiDungModel {
  final String hoTen;
  final String anhDaiDien;
  final int soNgayChuoi;
  final String capBac;
  final int tongDiem;
  final double tyLeDung;
  final int cauDung;
  final int cauSai;

  NguoiDungModel({
    required this.hoTen,
    required this.anhDaiDien,
    required this.soNgayChuoi,
    required this.capBac,
    required this.tongDiem,
    required this.tyLeDung,
    required this.cauDung,
    required this.cauSai,
  });
}
