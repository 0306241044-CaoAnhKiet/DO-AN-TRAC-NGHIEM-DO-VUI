
class ChuDe {
  final int maChuDe;
  final String tenChuDe;
  final String moTa;
  final String iconKey;
  final int soLuongCauHoi;

  ChuDe({
    required this.maChuDe,
    required this.tenChuDe,
    required this.moTa,
    required this.iconKey,
    required this.soLuongCauHoi,
  });

  factory ChuDe.fromJson(Map<String, dynamic> json) {
    return ChuDe(
      maChuDe: int.tryParse(
            json['MaChuDe']?.toString() ?? '',
          ) ??
          0,
      tenChuDe: json['TenChuDe']?.toString() ?? '',
      moTa: json['MoTa']?.toString() ?? '',
      iconKey: json['IconKey']?.toString() ?? 'park_outlined',
      soLuongCauHoi: int.tryParse(
            json['SoLuongCauHoi']?.toString() ?? '',
          ) ??
          0,
    );
  }
}
class ThongKeChuDe {
  final int tongSoChuDe;

  ThongKeChuDe({
    required this.tongSoChuDe,
  });

  factory ThongKeChuDe.fromJson(Map<String, dynamic> json) {
    return ThongKeChuDe(
      tongSoChuDe:
          int.tryParse(json['tongSoChuDe']?.toString() ?? '') ?? 0,
    );
  }
}