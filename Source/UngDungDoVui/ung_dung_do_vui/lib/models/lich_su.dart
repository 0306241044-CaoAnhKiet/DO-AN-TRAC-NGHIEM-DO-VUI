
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
  final String tenChuDe;
  final String thoiGian;
  final int soCauDung;
  final int tongSoCau;
  final int diemElo;
  final String diem;
  final bool chienThang;
  final bool luyenTheoChuDe;
  final String loaiChuDe;

  TranDauModel({
    required this.tenChuDe,
    required this.thoiGian,
    required this.soCauDung,
    required this.tongSoCau,
    required this.diemElo,
    required this.diem,
    required this.chienThang,
    required this.luyenTheoChuDe,
    required this.loaiChuDe,
  });
}
