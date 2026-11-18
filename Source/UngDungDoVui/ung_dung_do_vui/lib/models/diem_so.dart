import 'lich_su.dart';

class KetQuaVongThi {
  final String tenBoDe;
  final int tongDiem;
  final int soCauDung;
  final int tongSoCau;
  final int chuoiComboCaoNhat;
  final Duration thoiGianHoanThanh;
  final List<ChiTietTraLoi> chiTiet;

  KetQuaVongThi({
    required this.tenBoDe,
    required this.tongDiem,
    required this.soCauDung,
    required this.tongSoCau,
    required this.chuoiComboCaoNhat,
    required this.thoiGianHoanThanh,
    required this.chiTiet,
  });

  int get soCauSai => tongSoCau - soCauDung;

  int get tyLeChinhXac =>
      tongSoCau == 0 ? 0 : ((soCauDung / tongSoCau) * 100).round();

  double get tocDoTrungBinhGiay =>
      tongSoCau == 0 ? 0 : thoiGianHoanThanh.inSeconds / tongSoCau;

  String get danhGiaXepLoai {
    if (tyLeChinhXac >= 80) return 'Xuất Sắc!';
    if (tyLeChinhXac >= 50) return 'Khá Tốt!';
    return 'Cố Gắng Lên!';
  }
}