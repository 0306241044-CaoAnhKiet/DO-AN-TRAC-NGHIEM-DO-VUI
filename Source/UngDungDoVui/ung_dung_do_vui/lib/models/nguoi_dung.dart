class NguoiDung {

  final String id;
  final String hoTen;
  final String bacHang;
  int chuoiNgay;
  int xepHang;
  int tongDiem;

  NguoiDung({
    required this.id,
    required this.hoTen,
    required this.bacHang,
    this.chuoiNgay = 0,
    this.xepHang = 12450,
    this.tongDiem = 40,

  final int maNguoiDung;
  final String tenTaiKhoan;
  final String matKhau;

  NguoiDung({
    required this.maNguoiDung,
    required this.tenTaiKhoan,
    required this.matKhau,

  });
}