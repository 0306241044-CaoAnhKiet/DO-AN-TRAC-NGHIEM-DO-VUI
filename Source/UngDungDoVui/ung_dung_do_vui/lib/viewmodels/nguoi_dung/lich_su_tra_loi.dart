
import 'package:ung_dung_do_vui/models/lich_su.dart';

class LichSuTraLoiViewModel {
  int tabDangChon = 0;

  final PhongDoModel phongDo = PhongDoModel(
    soLuotThi: 48,
    tyLeThang: 78,
    tongDiem: '15.2k',
    hang: 'Bạch Kim III',
    diemHang: 78,
  );

  final List<TranDauModel> danhSachHomNay = [
    TranDauModel(
      tenChuDe: 'Văn Học Dân Gian',
      thoiGian: '14:20',
      soCauDung: 26,
      tongSoCau: 30,
      diemElo: 87,
      diem: '87',
      chienThang: true,
      luyenTheoChuDe: false,
      loaiChuDe: 'van_hoc',
    ),
  ];

  final List<TranDauModel> danhSachHomQua = [
    TranDauModel(
      tenChuDe: 'Khoa Học Tự Nhiên',
      thoiGian: '21:05',
      soCauDung: 5,
      tongSoCau: 15,
      diemElo: -87,
      diem: '87',
      chienThang: false,
      luyenTheoChuDe: true,
      loaiChuDe: 'khoa_hoc',
    ),
  ];

  void chonTab(int index) {
    tabDangChon = index;
  }

  List<TranDauModel> locDanhSach(
    List<TranDauModel> danhSach,
  ) {
    if (tabDangChon == 0) {
      return danhSach;
    }

    return danhSach
        .where((tran) => tran.luyenTheoChuDe)
        .toList();
  }
}
