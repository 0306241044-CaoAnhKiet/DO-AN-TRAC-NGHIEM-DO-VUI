class NguoiDung {
  final String id;
  final int maNguoiDung;
  final String tenTaiKhoan;
  final String hoTen;
  final String bacHang;

  int chuoiNgay;
  int xepHang;
  int tongDiem;

  NguoiDung({
    required this.id,
    required this.maNguoiDung,
    required this.tenTaiKhoan,
    required this.hoTen,
    required this.bacHang,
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
