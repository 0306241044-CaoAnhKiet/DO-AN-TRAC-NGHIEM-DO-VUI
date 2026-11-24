import 'dap_an.dart';

class CauHoi {
  // Các thuộc tính của phiên bản 1
  final String id;
  final String chuDeId;
  final String tenChuDe;
  final String noiDung;
  final int diemThuong;
  final List<DapAn> danhSachDapAn;
  final String maDapAnDung;

  // Các thuộc tính của phiên bản 2
  final int maCauHoi;
  final int maChuDe;
  final String noiDungCauHoi;
  final List<DapAn> dapAn;

  CauHoi({
    String? id,
    String? chuDeId,
    this.tenChuDe = '',
    String? noiDung,
    this.diemThuong = 1,
    List<DapAn>? danhSachDapAn,
    this.maDapAnDung = '',
    int? maCauHoi,
    int? maChuDe,
    String? noiDungCauHoi,
    List<DapAn>? dapAn,
  }) : id = id ?? (maCauHoi?.toString() ?? ''),
       chuDeId = chuDeId ?? (maChuDe?.toString() ?? ''),
       noiDung = noiDung ?? noiDungCauHoi ?? '',
       maCauHoi = maCauHoi ?? int.tryParse(id ?? '') ?? 0,
       maChuDe = maChuDe ?? int.tryParse(chuDeId ?? '') ?? 0,
       noiDungCauHoi = noiDungCauHoi ?? noiDung ?? '',
       danhSachDapAn = danhSachDapAn ?? dapAn ?? [],
       dapAn = dapAn ?? danhSachDapAn ?? [];

  factory CauHoi.fromJson(Map<String, dynamic> json) {
    final rawDapAn =
        (json['danhSachDapAn'] ?? json['dapAn'] ?? []) as List<dynamic>;

    final danhSachDapAn = rawDapAn
        .map((item) => DapAn.fromJson(Map<String, dynamic>.from(item)))
        .toList();

    String dapAnDungId = (json['maDapAnDung'] ?? '').toString();

    if (dapAnDungId.isEmpty) {
      for (final da in danhSachDapAn) {
        if (da.laDapAnDung) {
          dapAnDungId = da.maDapAn;
          break;
        }
      }
    }

    final id = (json['id'] ?? json['maCauHoi'] ?? json['MaCauHoi'] ?? '')
        .toString();

    final chuDeId =
        (json['chuDeId'] ?? json['maChuDe'] ?? json['MaChuDe'] ?? '')
            .toString();

    final noiDung =
        (json['noiDung'] ??
                json['noiDungCauHoi'] ??
                json['NoiDungCauHoi'] ??
                '')
            .toString();

    return CauHoi(
      id: id,
      chuDeId: chuDeId,
      maCauHoi: int.tryParse(id) ?? 0,
      maChuDe: int.tryParse(chuDeId) ?? 0,
      tenChuDe: (json['tenChuDe'] ?? json['TenChuDe'] ?? '').toString(),
      noiDung: noiDung,
      noiDungCauHoi: noiDung,
      diemThuong: int.tryParse(json['diemThuong']?.toString() ?? '') ?? 1,
      danhSachDapAn: danhSachDapAn,
      dapAn: danhSachDapAn,
      maDapAnDung: dapAnDungId,
    );
  }
}

class ThongKeCauHoi {
  final int tongSoCauHoi;

  ThongKeCauHoi({required this.tongSoCauHoi});

  factory ThongKeCauHoi.fromJson(Map<String, dynamic> json) {
    return ThongKeCauHoi(
      tongSoCauHoi: int.tryParse(json['tongSoCauHoi']?.toString() ?? '') ?? 0,
    );
  }
}
