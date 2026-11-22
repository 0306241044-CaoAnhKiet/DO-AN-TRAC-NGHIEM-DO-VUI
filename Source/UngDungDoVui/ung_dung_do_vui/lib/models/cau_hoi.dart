import 'dap_an.dart';

class CauHoi {
  final String id;
  final String chuDeId;
  final String tenChuDe;
  final String noiDung;
  final int diemThuong;
  final List<DapAn> danhSachDapAn;
  final String maDapAnDung;

  const CauHoi({
    required this.id,
    required this.chuDeId,
    required this.tenChuDe,
    required this.noiDung,
    this.diemThuong = 10,
    required this.danhSachDapAn,
    required this.maDapAnDung,
  });

  factory CauHoi.fromJson(Map<String, dynamic> json) {
    final rawDapAn = (json['danhSachDapAn'] as List<dynamic>? ?? [])
        .map((e) => DapAn.fromJson(e as Map<String, dynamic>))
        .toList();

    String dapAnDungId = (json['maDapAnDung'] ?? '').toString();
    if (dapAnDungId.isEmpty) {
      for (final da in rawDapAn) {
        if (da.laDapAnDung) {
          dapAnDungId = da.maDapAn;
          break;
        }
      }
    }

    return CauHoi(
      id: (json['id'] ?? json['MaCauHoi'] ?? '').toString(),
      chuDeId: (json['chuDeId'] ?? json['MaChuDe'] ?? '').toString(),
      tenChuDe: (json['tenChuDe'] ?? json['TenChuDe'] ?? '').toString(),
      noiDung: (json['noiDung'] ?? json['NoiDungCauHoi'] ?? '').toString(),
      diemThuong: json['diemThuong'] ?? 10,
      danhSachDapAn: rawDapAn,
      maDapAnDung: dapAnDungId,
    );
  }
}