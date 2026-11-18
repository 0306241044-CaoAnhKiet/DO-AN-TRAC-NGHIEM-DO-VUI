import 'package:flutter/material.dart';
import '../../models/diem_danh.dart';

class DiemDanhViewModel extends ChangeNotifier {
  static final DiemDanhViewModel instance = DiemDanhViewModel._internal();

  DiemDanhViewModel._internal() {
    _khoiTaoLoTrinh();
  }

  int _tongDiem = 0;
  int _chuoiNgay = 0;
  int _ngayHomNayIndex = 0;
  DateTime? _ngayDiemDanhGanNhat;
  late List<NgayDiemDanh> _danhSach7Ngay;

  void _khoiTaoLoTrinh() {
    const List<int> mucDiem = [1, 1, 1, 1, 2, 1, 1];
    _danhSach7Ngay = List.generate(7, (index) {
      return NgayDiemDanh(
        ngayThu: index + 1,
        diemThuong: mucDiem[index],
        daNhan: false,
        laNgayDacBiet: index == 4,
      );
    });
  }

  int get tongDiem => _tongDiem;
  int get chuoiNgay => _chuoiNgay;
  int get ngayHomNayIndex => _ngayHomNayIndex;
  List<NgayDiemDanh> get danhSach7Ngay => _danhSach7Ngay;
  int get tuanHienTai => (_chuoiNgay ~/ 7) + 1;
  int get diemHomNay => _danhSach7Ngay[_ngayHomNayIndex].diemThuong;

  bool get daDiemDanhHomNay {
    if (_ngayDiemDanhGanNhat == null) return false;
    final now = DateTime.now();
    return _ngayDiemDanhGanNhat!.year == now.year &&
        _ngayDiemDanhGanNhat!.month == now.month &&
        _ngayDiemDanhGanNhat!.day == now.day;
  }

  void congDiem(int diem) {
    if (diem > 0) {
      _tongDiem += diem;
      notifyListeners();
    }
  }

  int thucHienDiemDanh() {
    if (daDiemDanhHomNay) return 0;
    final ngayHienTai = _danhSach7Ngay[_ngayHomNayIndex];
    final int diemNhanDuoc = ngayHienTai.diemThuong;

    ngayHienTai.daNhan = true;
    _ngayDiemDanhGanNhat = DateTime.now();
    _chuoiNgay += 1;
    _tongDiem += diemNhanDuoc;

    if (_ngayHomNayIndex < 6) {
      _ngayHomNayIndex += 1;
    }

    notifyListeners();
    return diemNhanDuoc;
  }
}

class QuanLyDiemDanh {
  static int get tongDiem => DiemDanhViewModel.instance.tongDiem;
  static int get chuoiNgay => DiemDanhViewModel.instance.chuoiNgay;
  static void congDiem(int diem) => DiemDanhViewModel.instance.congDiem(diem);
}