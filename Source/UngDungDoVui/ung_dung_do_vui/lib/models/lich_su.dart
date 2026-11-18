<<<<<<< Updated upstream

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
=======
import 'cau_hoi.dart';

class ChiTietTraLoi {
  final CauHoi cauHoi;
  final int? indexDaChon;

  const ChiTietTraLoi({
    required this.cauHoi,
    required this.indexDaChon,
  });

  bool get laDung =>
      indexDaChon != null && indexDaChon == cauHoi.indexDapAnDung;
}

class KetQuaLamBai {
  final String maChuDe;
  final String tieuDeChuDe;
  final int tongDiemDatDuoc;
  final int soCauDung;
  final int tongSoCau;
  final int chuoiComboCaoNhat;
  final int thoiGianLamGiay;
  final List<ChiTietTraLoi> danhSachChiTiet;

  const KetQuaLamBai({
    required this.maChuDe,
    required this.tieuDeChuDe,
    required this.tongDiemDatDuoc,
    required this.soCauDung,
    required this.tongSoCau,
    required this.chuoiComboCaoNhat,
    required this.thoiGianLamGiay,
    required this.danhSachChiTiet,
  });

  int get soCauSai => tongSoCau - soCauDung;

  int get doChuanXacPhanTram =>
      tongSoCau == 0 ? 0 : ((soCauDung / tongSoCau) * 100).round();

  double get tocDoTrungBinhGiay =>
      tongSoCau == 0 ? 0 : thoiGianLamGiay / tongSoCau;

  String get danhGiaXepLoai {
    if (doChuanXacPhanTram >= 80) return 'Xuất Sắc!';
    if (doChuanXacPhanTram >= 50) return 'Khá Tốt!';
    return 'Cố Gắng Lên!';
  }
}
>>>>>>> Stashed changes
