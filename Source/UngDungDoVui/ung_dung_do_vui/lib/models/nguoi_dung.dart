class NguoiDung {
  // Thông tin người dùng
  final String id;
  final String hoTen;
  final String bacHang;
  final String anhDaiDien;
  final String soDienThoai;

  // Thông tin thống kê
  int chuoiNgay;
  int xepHang;
  int tongDiem;
  int cauDung;
  int cauSai;

  // Thông tin đăng nhập
  final int maNguoiDung;
  final String tenTaiKhoan;
  final String matKhau;

  // Các getter phục vụ màn hình hồ sơ
  int get soNgayChuoi => chuoiNgay;

  String get capBac => bacHang;

  double get tyLeDung {
    final tongCau = cauDung + cauSai;
    if (tongCau == 0) return 0;
    return cauDung / tongCau * 100;
  }

  NguoiDung({
    this.id = '',
    this.hoTen = '',
    this.bacHang = '',
    this.anhDaiDien = '',
    this.soDienThoai = '',
    this.chuoiNgay = 0,
    this.xepHang = 12450,
    this.tongDiem = 40,
    this.cauDung = 0,
    this.cauSai = 0,
    this.maNguoiDung = 0,
    this.tenTaiKhoan = '',
    this.matKhau = '',
  });

  factory NguoiDung.fromJson(Map<String, dynamic> json) {
    int laySo(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    String layGiaTri(dynamic value, [String macDinh = '']) {
      return value?.toString() ?? macDinh;
    }

    return NguoiDung(
      maNguoiDung: laySo(json['maNguoiDung'] ?? json['MaNguoiDung']),
      tenTaiKhoan: layGiaTri(json['tenTaiKhoan'] ?? json['TenTaiKhoan']),
      matKhau: layGiaTri(json['matKhau'] ?? json['MatKhau']),
      id: layGiaTri(json['id'] ?? json['ID']),
      hoTen: layGiaTri(
        json['hoTen'] ??
            json['HoTen'] ??
            json['tenHienThi'] ??
            json['TenHienThi'],
      ),
      bacHang: layGiaTri(
        json['bacHang'] ??
            json['BacHang'] ??
            json['tenCapBac'] ??
            json['TenCapBac'],
      ),
      anhDaiDien: layGiaTri(
        json['anhDaiDien'] ??
            json['AnhDaiDien'] ??
            json['avatar'] ??
            json['Avatar'],
      ),
      soDienThoai: layGiaTri(json['soDienThoai'] ?? json['SoDienThoai']),
      chuoiNgay: laySo(json['chuoiNgay'] ?? json['ChuoiNgay']),
      xepHang: laySo(json['xepHang'] ?? json['XepHang']),
      tongDiem: laySo(
        json['tongDiem'] ??
            json['TongDiem'] ??
            json['diemSo'] ??
            json['DiemSo'],
      ),
      cauDung: laySo(
        json['cauDung'] ??
            json['CauDung'] ??
            json['soCauDung'] ??
            json['SoCauDung'],
      ),
      cauSai: laySo(
        json['cauSai'] ??
            json['CauSai'] ??
            json['soCauSai'] ??
            json['SoCauSai'],
      ),
    );
  }
}
