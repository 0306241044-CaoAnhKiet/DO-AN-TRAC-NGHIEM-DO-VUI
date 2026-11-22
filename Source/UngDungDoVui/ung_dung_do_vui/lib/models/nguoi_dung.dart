
class NguoiDung {
  final int maNguoiDung;
  final String tenTaiKhoan;
  final String tenHienThi;
  final String sdt;
  final String anhDaiDien;

  final int diemSo;
  final int? maCapBac;
  final String tenCapBac;
  final int diemYeuCau;
  final String iconKey;

  final bool trangThai;
  final DateTime? thoiGianKhoaDen;

  final int soBaiDaLam;
  final int soCauDung;
  final int soCauSai;

  NguoiDung({
    required this.maNguoiDung,
    required this.tenTaiKhoan,
    required this.tenHienThi,
    required this.sdt,
    required this.anhDaiDien,
    required this.diemSo,
    this.maCapBac,
    required this.tenCapBac,
    required this.diemYeuCau,
    this.iconKey = 'stars',
    required this.trangThai,
    this.thoiGianKhoaDen,
    required this.soBaiDaLam,
    required this.soCauDung,
    required this.soCauSai,
  });

  factory NguoiDung.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    bool parseTrangThai(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value == 1;

      return value.toString() == '1' ||
          value.toString().toLowerCase() == 'true';
    }

    int? parseNullableInt(dynamic value) {
      if (value == null) return null;
      return parseInt(value);
    }

    return NguoiDung(
      maNguoiDung: parseInt(json['MaNguoiDung']),

      tenTaiKhoan: json['TenTaiKhoan']?.toString() ?? '',
      tenHienThi: json['TenHienThi']?.toString() ?? '',
      sdt: json['SDT']?.toString() ?? '',
      anhDaiDien: json['AnhDaiDien']?.toString() ?? '',

      diemSo: parseInt(json['DiemSo']),
      maCapBac: parseNullableInt(json['MaCapBac']),
      tenCapBac:
          json['TenCapBac']?.toString() ?? 'Chưa có cấp bậc',
      diemYeuCau: parseInt(json['DiemYeuCau']),

      // Icon của cấp bậc lấy từ bảng CapBac
      iconKey: json['IconKey']?.toString() ?? 'stars',

      trangThai: parseTrangThai(json['TrangThai']),

      thoiGianKhoaDen: json['ThoiGianKhoaDen'] == null
          ? null
          : DateTime.tryParse(
              json['ThoiGianKhoaDen'].toString(),
            ),

      // Hỗ trợ cả hai cách đặt tên từ API
      soBaiDaLam: parseInt(
        json['SoBaiDaLam'] ?? json['SoLanLamBai'],
      ),

      soCauDung: parseInt(
        json['SoCauDung'] ?? json['TongCauDung'],
      ),

      soCauSai: parseInt(
        json['SoCauSai'] ?? json['TongCauSai'],
      ),
    );
  }

  String get maHienThi =>
      '#ND${maNguoiDung.toString().padLeft(3, '0')}';

  String get tenDangNhapHienThi => '@$tenTaiKhoan';

  String get trangThaiHienThi =>
      trangThai ? 'Đang hoạt động' : 'Đã khóa';

  String get thoiGianKhoaHienThi {
    if (thoiGianKhoaDen == null) return 'Khóa vĩnh viễn';

    final ngay = thoiGianKhoaDen!.toLocal();

    return 'Mở khóa ngày '
        '${ngay.day.toString().padLeft(2, '0')}/'
        '${ngay.month.toString().padLeft(2, '0')}/'
        '${ngay.year}';
  }
}
class ThongKeNguoiDung {
  final int tongSoTaiKhoan;

  ThongKeNguoiDung({
    required this.tongSoTaiKhoan,
  });

  factory ThongKeNguoiDung.fromJson(Map<String, dynamic> json) {
    return ThongKeNguoiDung(
      tongSoTaiKhoan:
          int.tryParse(json['tongSoTaiKhoan']?.toString() ?? '') ?? 0,
    );
  }
}