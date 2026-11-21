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
  final String soDienThoai;
  final String anhDaiDien;
  final int soNgayChuoi;
  final String capBac;
  final int tongDiem;
  final double tyLeDung;
  final int cauDung;
  final int cauSai;

  NguoiDungModel({
    required this.hoTen,
    required this.soDienThoai,
    required this.anhDaiDien,
    required this.soNgayChuoi,
    required this.capBac,
    required this.tongDiem,
    required this.tyLeDung,
    required this.cauDung,
    required this.cauSai,
  });

  factory NguoiDungModel.fromJson(Map<String, dynamic> json) {
    final int soCauDaTraLoi =
        int.tryParse(
          (json['soCauDaTraLoi'] ?? json['SoCauDaTraLoi'] ?? 0).toString(),
        ) ??
        0;

    final int cauDung =
        int.tryParse(
          (json['tongCauDung'] ?? json['TongCauDung'] ?? 0).toString(),
        ) ??
        0;

    final int cauSai =
        int.tryParse(
          (json['tongCauSai'] ?? json['TongCauSai'] ?? 0).toString(),
        ) ??
        0;

    final double tyLeDung = soCauDaTraLoi > 0
        ? cauDung / soCauDaTraLoi * 100
        : 0;

    return NguoiDungModel(
      hoTen:
          (json['tenHienThi'] ??
                  json['TenHienThi'] ??
                  json['tenTaiKhoan'] ??
                  json['TenTaiKhoan'] ??
                  '')
              .toString(),

      soDienThoai: (json['soDienThoai'] ?? json['SDT'] ?? '').toString(),

      anhDaiDien: (json['anhDaiDien'] ?? json['AnhDaiDien'] ?? '').toString(),

      soNgayChuoi:
          int.tryParse(
            (json['chuoiNgay'] ?? json['ChuoiNgay'] ?? 0).toString(),
          ) ??
          0,

      capBac: (json['tenCapBac'] ?? json['TenCapBac'] ?? '').toString(),

      tongDiem:
          int.tryParse((json['diemSo'] ?? json['DiemSo'] ?? 0).toString()) ?? 0,

      tyLeDung: tyLeDung,
      cauDung: cauDung,
      cauSai: cauSai,
    );
  }
}
