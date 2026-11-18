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