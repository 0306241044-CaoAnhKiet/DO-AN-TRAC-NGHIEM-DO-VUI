
import 'package:ung_dung_do_vui/models/xep_hang.dart';

class BangXepHangViewModel {
  int tabDangChon = 3;

  final List<String> danhMuc = [
    'Động vật',
    'Phổ biến',
    'Mới nhất',
    'Trí tuệ',
  ];

  final List<XepHangModel> top3 = [
    XepHangModel(
      hang: 1,
      ten: 'Nguyễn Văn A',
      diem: 1132,
    ),
    XepHangModel(
      hang: 2,
      ten: 'Nguyễn Văn A',
      diem: 765,
    ),
    XepHangModel(
      hang: 3,
      ten: 'Nguyễn Văn A',
      diem: 400,
    ),
  ];

  final List<XepHangModel> danhSachXepHang = [
    XepHangModel(hang: 4, ten: 'Nguyễn Văn A', diem: 765),
    XepHangModel(hang: 5, ten: 'Nguyễn Văn B', diem: 700),
    XepHangModel(hang: 6, ten: 'Nguyễn Văn C', diem: 650),
    XepHangModel(hang: 7, ten: 'Nguyễn Văn D', diem: 600),
  ];

  void chonTab(int index) {
    tabDangChon = index;
  }
}
