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
    this.bacHang = 'Chưa xếp hạng',
    this.chuoiNgay = 0,
    this.xepHang = 0,
    this.tongDiem = 0,
  });

  factory NguoiDung.fromJson(Map<String, dynamic> json) {
    int laySo(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    dynamic layGiaTri(String key, String keyVietHoa) {
      return json[key] ?? json[keyVietHoa];
    }

    final maND = laySo(layGiaTri('maNguoiDung', 'MaNguoiDung'));

    return NguoiDung(
      id: '$maND',
      maNguoiDung: maND,
      tenTaiKhoan: '${layGiaTri('tenTaiKhoan', 'TenTaiKhoan') ?? ''}',
      hoTen: '${layGiaTri('tenHienThi', 'TenHienThi') ?? ''}',
      bacHang: '${layGiaTri('tenCapBac', 'TenCapBac') ?? 'Chưa xếp hạng'}',
      chuoiNgay: laySo(layGiaTri('chuoiNgay', 'ChuoiNgay')),
      xepHang: laySo(layGiaTri('xepHang', 'XepHang')),
      tongDiem: laySo(layGiaTri('diemSo', 'DiemSo')),
    );
  }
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
