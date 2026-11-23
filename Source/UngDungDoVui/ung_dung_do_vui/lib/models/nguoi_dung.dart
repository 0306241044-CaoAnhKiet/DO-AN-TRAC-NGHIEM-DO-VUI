class NguoiDung {
  // Thông tin định danh và đăng nhập
  final int maNguoiDung;
  final String id;
  final String tenTaiKhoan;
  final String matKhau;

  // Thông tin cá nhân
  final String hoTen;
  final String tenHienThi;
  final String anhDaiDien;
  final String sdt;
  final String soDienThoai;

  // Thông tin cấp bậc
  final int? maCapBac;
  final String tenCapBac;
  final String bacHang;
  final int diemYeuCau;
  final String iconKey;

  // Trạng thái tài khoản
  final bool trangThai;
  final DateTime? thoiGianKhoaDen;

  // Thống kê
  int chuoiNgay;
  int xepHang;
  int soBaiDaLam;

  int _diem = 0;
  int _cauDung = 0;
  int _cauSai = 0;

  // Điểm số: hỗ trợ cả hai tên thuộc tính
  int get diemSo => _diem;
  set diemSo(int value) => _diem = value;

  int get tongDiem => _diem;
  set tongDiem(int value) => _diem = value;

  // Số câu đúng: hỗ trợ cả hai tên thuộc tính
  int get cauDung => _cauDung;
  set cauDung(int value) => _cauDung = value;

  int get soCauDung => _cauDung;
  set soCauDung(int value) => _cauDung = value;

  // Số câu sai: hỗ trợ cả hai tên thuộc tính
  int get cauSai => _cauSai;
  set cauSai(int value) => _cauSai = value;

  int get soCauSai => _cauSai;
  set soCauSai(int value) => _cauSai = value;

  // Getter phục vụ màn hình hồ sơ
  int get soNgayChuoi => chuoiNgay;

  String get capBac => bacHang;

  double get tyLeDung {
    final tongCau = cauDung + cauSai;
    if (tongCau == 0) return 0;
    return cauDung / tongCau * 100;
  }

  NguoiDung({
    this.maNguoiDung = 0,
    this.id = '',
    this.tenTaiKhoan = '',
    this.matKhau = '',

    String? hoTen,
    String? tenHienThi,

    this.anhDaiDien = '',

    String? sdt,
    String? soDienThoai,

    this.maCapBac,
    String? tenCapBac,
    String? bacHang,

    this.diemYeuCau = 0,
    this.iconKey = 'stars',

    this.trangThai = true,
    this.thoiGianKhoaDen,

    this.chuoiNgay = 0,
    this.xepHang = 12450,
    this.soBaiDaLam = 0,

    int diemSo = 40,
    int? tongDiem,

    int soCauDung = 0,
    int? cauDung,

    int soCauSai = 0,
    int? cauSai,
  }) : hoTen = hoTen ?? tenHienThi ?? '',
       tenHienThi = tenHienThi ?? hoTen ?? '',
       sdt = sdt ?? soDienThoai ?? '',
       soDienThoai = soDienThoai ?? sdt ?? '',
       tenCapBac = tenCapBac ?? bacHang ?? 'Chưa có cấp bậc',
       bacHang = bacHang ?? tenCapBac ?? 'Chưa có cấp bậc' {
    _diem = tongDiem ?? diemSo;
    _cauDung = cauDung ?? soCauDung;
    _cauSai = cauSai ?? soCauSai;
  }

  factory NguoiDung.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    int? parseNullableInt(dynamic value) {
      if (value == null) return null;
      return parseInt(value);
    }

    bool parseTrangThai(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value == 1;

      return value.toString() == '1' ||
          value.toString().toLowerCase() == 'true';
    }

    final ma = parseInt(json['maNguoiDung'] ?? json['MaNguoiDung']);

    final taiKhoan = (json['tenTaiKhoan'] ?? json['TenTaiKhoan'] ?? '')
        .toString();

    final ten =
        (json['hoTen'] ??
                json['HoTen'] ??
                json['tenHienThi'] ??
                json['TenHienThi'] ??
                '')
            .toString();

    final capBac =
        (json['bacHang'] ??
                json['BacHang'] ??
                json['tenCapBac'] ??
                json['TenCapBac'] ??
                'Chưa có cấp bậc')
            .toString();

    final dienThoai =
        (json['sdt'] ??
                json['SDT'] ??
                json['soDienThoai'] ??
                json['SoDienThoai'] ??
                '')
            .toString();

    final diem = parseInt(
      json['diemSo'] ?? json['DiemSo'] ?? json['tongDiem'] ?? json['TongDiem'],
    );

    final dung = parseInt(
      json['soCauDung'] ??
          json['SoCauDung'] ??
          json['cauDung'] ??
          json['CauDung'] ??
          json['TongCauDung'],
    );

    final sai = parseInt(
      json['soCauSai'] ??
          json['SoCauSai'] ??
          json['cauSai'] ??
          json['CauSai'] ??
          json['TongCauSai'],
    );

    return NguoiDung(
      maNguoiDung: ma,
      id: (json['id'] ?? json['ID'] ?? ma.toString()).toString(),
      tenTaiKhoan: taiKhoan,
      matKhau: (json['matKhau'] ?? json['MatKhau'] ?? '').toString(),

      hoTen: ten,
      tenHienThi: ten,

      anhDaiDien:
          (json['anhDaiDien'] ??
                  json['AnhDaiDien'] ??
                  json['avatar'] ??
                  json['Avatar'] ??
                  '')
              .toString(),

      sdt: dienThoai,
      soDienThoai: dienThoai,

      maCapBac: parseNullableInt(json['maCapBac'] ?? json['MaCapBac']),
      tenCapBac: capBac,
      bacHang: capBac,

      diemSo: diem,
      tongDiem: diem,

      diemYeuCau: parseInt(json['diemYeuCau'] ?? json['DiemYeuCau']),

      iconKey: (json['iconKey'] ?? json['IconKey'] ?? 'stars').toString(),

      trangThai: parseTrangThai(json['trangThai'] ?? json['TrangThai']),

      thoiGianKhoaDen:
          (json['thoiGianKhoaDen'] ?? json['ThoiGianKhoaDen']) == null
          ? null
          : DateTime.tryParse(
              (json['thoiGianKhoaDen'] ?? json['ThoiGianKhoaDen']).toString(),
            ),

      soBaiDaLam: parseInt(
        json['soBaiDaLam'] ?? json['SoBaiDaLam'] ?? json['SoLanLamBai'],
      ),

      chuoiNgay: parseInt(json['chuoiNgay'] ?? json['ChuoiNgay']),

      xepHang: parseInt(json['xepHang'] ?? json['XepHang']),

      soCauDung: dung,
      cauDung: dung,

      soCauSai: sai,
      cauSai: sai,
    );
  }

  // Mã hiển thị người dùng
  String get maHienThi => '#ND${maNguoiDung.toString().padLeft(3, '0')}';

  // Tên đăng nhập hiển thị
  String get tenDangNhapHienThi => '@$tenTaiKhoan';

  // Trạng thái hiển thị
  String get trangThaiHienThi => trangThai ? 'Đang hoạt động' : 'Đã khóa';

  // Thời gian khóa hiển thị
  String get thoiGianKhoaHienThi {
    if (thoiGianKhoaDen == null) return 'Khóa vĩnh viễn';

    final ngay = thoiGianKhoaDen!.toLocal();

    return 'Mở khóa ngày '
        '${ngay.day.toString().padLeft(2, '0')}/'
        '${ngay.month.toString().padLeft(2, '0')}/'
        '${ngay.year}';
  }
}

// Thống kê người dùng
class ThongKeNguoiDung {
  final int tongSoTaiKhoan;

  ThongKeNguoiDung({required this.tongSoTaiKhoan});

  factory ThongKeNguoiDung.fromJson(Map<String, dynamic> json) {
    return ThongKeNguoiDung(
      tongSoTaiKhoan:
          int.tryParse(json['tongSoTaiKhoan']?.toString() ?? '') ?? 0,
    );
  }
}
