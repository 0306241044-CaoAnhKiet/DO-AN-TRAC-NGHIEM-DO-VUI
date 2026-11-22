import 'dap_an.dart';

class CauHoi {
  final int maCauHoi;
  final int maChuDe;
  final String tenChuDe;
  final String noiDungCauHoi;
  final List<DapAn> dapAn;

  CauHoi({
    required this.maCauHoi,
    required this.maChuDe,
    required this.tenChuDe,
    required this.noiDungCauHoi,
    required this.dapAn,
  });

  factory CauHoi.fromJson(Map<String, dynamic> json) {
    final danhSachDapAn = json['dapAn'] as List<dynamic>? ?? [];

    return CauHoi(
      maCauHoi: int.tryParse(json['maCauHoi']?.toString() ?? '') ?? 0,
      maChuDe: int.tryParse(json['maChuDe']?.toString() ?? '') ?? 0,
      tenChuDe: json['tenChuDe']?.toString() ?? '',
      noiDungCauHoi: json['noiDungCauHoi']?.toString() ?? '',
      dapAn: danhSachDapAn
          .map((item) => DapAn.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
    );
  }
}
class ThongKeCauHoi {
  final int tongSoCauHoi;

  ThongKeCauHoi({
    required this.tongSoCauHoi,
  });

  factory ThongKeCauHoi.fromJson(Map<String, dynamic> json) {
    return ThongKeCauHoi(
      tongSoCauHoi:
          int.tryParse(json['tongSoCauHoi']?.toString() ?? '') ?? 0,
    );
  }
}