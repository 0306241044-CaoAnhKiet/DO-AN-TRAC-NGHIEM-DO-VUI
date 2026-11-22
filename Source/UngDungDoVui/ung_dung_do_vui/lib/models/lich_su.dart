import 'cau_hoi.dart';

class ChiTietTraLoi {
  final CauHoi cauHoi;
  final String? maDapAnDaChon;

  ChiTietTraLoi({required this.cauHoi, this.maDapAnDaChon});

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
  // Thông tin trận đấu của develop
  final int maBaiLam;
  final int maChuDe;
  final DateTime? thoiGianBatDau;
  final DateTime? thoiGianKetThuc;
  final int soCauSai;
  final int tongDiem;

  // Thông tin trận đấu của nhánh mới
  final String tenThoiGian;
  final int diemElo;
  final String diem;
  final bool chienThang;
  final bool luyenTheoChuDe;
  final String loaiChuDe;

  // Thông tin dùng chung
  final String tenChuDe;
  final int soCauDung;
  final int tongSoCau;

  TranDauModel({
    this.maBaiLam = 0,
    this.maChuDe = 0,
    required this.tenChuDe,
    this.thoiGianBatDau,
    this.thoiGianKetThuc,
    required this.soCauDung,
    this.soCauSai = 0,
    required this.tongSoCau,
    this.tongDiem = 0,
    String? thoiGian,
    this.diemElo = 0,
    this.diem = '',
    this.chienThang = false,
    this.luyenTheoChuDe = false,
    this.loaiChuDe = '',
  }) : tenThoiGian = thoiGian ?? '';

  String get thoiGian => tenThoiGian;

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
      thoiGian: json['ThoiGian']?.toString() ?? '',
      diemElo: (json['DiemElo'] as num?)?.toInt() ?? 0,
      diem: json['Diem']?.toString() ?? '',
      chienThang: json['ChienThang'] == true,
      luyenTheoChuDe: json['LuyenTheoChuDe'] == true,
      loaiChuDe: json['LoaiChuDe']?.toString() ?? '',
    );
  }
}
