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
