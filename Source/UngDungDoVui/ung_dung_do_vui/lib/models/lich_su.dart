import 'cau_hoi.dart';

class ChiTietTraLoi {
  final CauHoi cauHoi;
  final String? maDapAnDaChon;

  ChiTietTraLoi({
    required this.cauHoi,
    this.maDapAnDaChon,
  });

  bool get laDapAnDung => maDapAnDaChon == cauHoi.maDapAnDung;
}

class PhongDoModel {
  final int soLuotThi;
  final int tyLeThang;
  final String tongDiem;
  final String hang;
  final int diemHang;

  PhongDoModel({
    required this.soLuotThi,
    required this.tyLeThang,
    required this.tongDiem,
    required this.hang,
    required this.diemHang,
  });
}

class TranDauModel {
  final int maBaiLam;
  final int maChuDe;
  final String tenChuDe;
  final DateTime? thoiGianBatDau;
  final DateTime? thoiGianKetThuc;
  final int soCauDung;
  final int soCauSai;
  final int tongSoCau;
  final int tongDiem;

  TranDauModel({
    required this.maBaiLam,
    required this.maChuDe,
    required this.tenChuDe,
    this.thoiGianBatDau,
    this.thoiGianKetThuc,
    required this.soCauDung,
    required this.soCauSai,
    required this.tongSoCau,
    required this.tongDiem,
  });

  factory TranDauModel.fromJson(Map<String, dynamic> json) {
    return TranDauModel(
      maBaiLam: (json['MaBaiLam'] as num?)?.toInt() ?? 0,
      maChuDe: (json['MaChuDe'] as num?)?.toInt() ?? 0,
      tenChuDe: json['TenChuDe']?.toString() ?? 'Chủ đề không xác định',
      thoiGianBatDau: json['ThoiGianBatDau'] != null
          ? DateTime.tryParse(json['ThoiGianBatDau'].toString())
          : null,
      thoiGianKetThuc: json['ThoiGianKetThuc'] != null
          ? DateTime.tryParse(json['ThoiGianKetThuc'].toString())
          : null,
      soCauDung: (json['SoCauDung'] as num?)?.toInt() ?? 0,
      soCauSai: (json['SoCauSai'] as num?)?.toInt() ?? 0,
      tongSoCau: (json['TongSoCau'] as num?)?.toInt() ?? 0,
      tongDiem: (json['TongDiem'] as num?)?.toInt() ?? 0,
    );
  }
}
