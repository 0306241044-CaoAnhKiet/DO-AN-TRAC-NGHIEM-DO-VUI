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

class KetQuaLamBai {
  final String maChuDe;
  final String tieuDeChuDe;
  final int tongDiemDatDuoc;
  final int diemChuDeMoi;
  final int diemCapBacChuDe;
  final int diemCapBacThayDoi;
  final String tenCapBacChuDe;
  final int soCauDung;
  final int soCauChuaLam;
  final int tongSoCau;
  final int chuoiComboCaoNhat;
  final int thoiGianLamGiay;
  final List<ChiTietTraLoi> chiTiet;

  KetQuaLamBai({
    required this.maChuDe,
    required this.tieuDeChuDe,
    required this.tongDiemDatDuoc,
    this.diemChuDeMoi = 0,
    this.diemCapBacChuDe = 0,
    this.diemCapBacThayDoi = 0,
    this.tenCapBacChuDe = '',
    required this.soCauDung,
    this.soCauChuaLam = 0,
    required this.tongSoCau,
    required this.chuoiComboCaoNhat,
    required this.thoiGianLamGiay,
    required this.chiTiet,
  });

  bool get biXuThua => soCauChuaLam > 0;

  int get soCauSai => tongSoCau - soCauDung;

  int get doChuanXacPhanTram =>
      tongSoCau == 0 ? 0 : ((soCauDung / tongSoCau) * 100).round();

  double get tocDoTrungBinhGiay =>
      tongSoCau == 0 ? 0 : thoiGianLamGiay / tongSoCau;

  String get danhGiaXepLoai {
    if (biXuThua) return 'Bị Xử Thua!';
    if (doChuanXacPhanTram >= 80) return 'Xuất Sắc!';
    if (doChuanXacPhanTram >= 50) return 'Khá Tốt!';
    return 'Cố Gắng Lên!';
  }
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