import 'package:flutter/material.dart';
import '../../models/chu_de.dart';

class ChuDeViewModel extends ChangeNotifier {
  static final ChuDeViewModel instance = ChuDeViewModel._internal();

  ChuDeViewModel._internal();

  final List<String> boLoc = ['Tất cả', 'Phổ biến', 'Mới nhất', 'Trí tuệ'];

  final List<ChuDe> _danhSachChuDe = const [
    ChuDe(
      maChuDe: 'Âm nhạc',
      tenHienThi: 'ÂM NHẠC & NGHỆ THUẬT',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Dễ',
      mauDoKhoNen: Color(0xFFBBF7D0),
      mauDoKhoChu: Color(0xFF15803D),
      danhMucLoc: 'Mới nhất',
      icon: Icons.music_note_rounded,
      mauIconNen: Color(0xFF3B82F6),
      soCauMacDinh: 10,
      thoiGianPhut: 15,
    ),
    ChuDe(
      maChuDe: 'Thiên nhiên',
      tenHienThi: 'THIÊN NHIÊN & MÔI TRƯỜNG',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Trung Bình',
      mauDoKhoNen: Color(0xFFFEF08A),
      mauDoKhoChu: Color(0xFFA16207),
      danhMucLoc: 'Trí tuệ',
      icon: Icons.park_rounded,
      mauIconNen: Color(0xFF16A34A),
      soCauMacDinh: 10,
      thoiGianPhut: 15,
    ),
    ChuDe(
      maChuDe: 'Ẩm thực',
      tenHienThi: 'ẨM THỰC & MÓN ĂN',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Dễ',
      mauDoKhoNen: Color(0xFFBBF7D0),
      mauDoKhoChu: Color(0xFF15803D),
      danhMucLoc: 'Phổ biến',
      icon: Icons.ramen_dining_rounded,
      mauIconNen: Color(0xFFF97316),
      soCauMacDinh: 10,
      thoiGianPhut: 15,
    ),
    ChuDe(
      maChuDe: 'Động vật',
      tenHienThi: 'THẾ GIỚI ĐỘNG VẬT',
      moTa: '50 đề phong phú đa dạng',
      doKho: 'Khó',
      mauDoKhoNen: Color(0xFFFECACA),
      mauDoKhoChu: Color(0xFFB91C1C),
      danhMucLoc: 'Phổ biến',
      icon: Icons.pets_rounded,
      mauIconNen: Color(0xFFEAB308),
      soCauMacDinh: 10,
      thoiGianPhut: 15,
    ),
  ];

  final Map<String, int> soLanLamTheoChuDe = {};
  final Map<String, int> diemCaoNhatTheoChuDe = {};

  String _boLocDangChon = 'Tất cả';
  String _tuKhoaTimKiem = '';
  String? _chuDeDangChon;

  List<ChuDe> get danhSachChuDe => _danhSachChuDe;
  int get tongSoChuDe => _danhSachChuDe.length;
  String get boLocDangChon => _boLocDangChon;
  String get tuKhoaTimKiem => _tuKhoaTimKiem;
  String? get chuDeDangChon => _chuDeDangChon;

  List<ChuDe> get danhSachDaLoc {
    return _danhSachChuDe.where((cd) {
      final khopBoLoc =
          _boLocDangChon == 'Tất cả' || cd.danhMucLoc == _boLocDangChon;
      final tuKhoa = _tuKhoaTimKiem.trim().toLowerCase();
      final khopTimKiem = tuKhoa.isEmpty ||
          cd.tenHienThi.toLowerCase().contains(tuKhoa) ||
          cd.maChuDe.toLowerCase().contains(tuKhoa);
      return khopBoLoc && khopTimKiem;
    }).toList();
  }

  ChuDe? get chuDeGoiY {
    ChuDe? goiY;
    int maxTrongSo = 0;

    for (final cd in _danhSachChuDe) {
      final int soLan = soLanLamTheoChuDe[cd.maChuDe] ?? 0;
      final int diemCao = diemCaoNhatTheoChuDe[cd.maChuDe] ?? 0;
      if (soLan > 0) {
        final int trongSo = (soLan * 100) + diemCao;
        if (trongSo > maxTrongSo) {
          maxTrongSo = trongSo;
          goiY = cd;
        }
      }
    }
    return goiY;
  }

  void chonBoLoc(String tenLoc) {
    _boLocDangChon = tenLoc;
    notifyListeners();
  }

  void capNhatTuKhoa(String tuKhoa) {
    _tuKhoaTimKiem = tuKhoa;
    notifyListeners();
  }

 void chonChuDe(String? maChuDe) {
    _chuDeDangChon = maChuDe;
    
    // Dùng Future.microtask để dời lịch notifyListeners() sang sau khi build xong
    Future.microtask(() {
      notifyListeners();
    });
  }

  void ghiNhanKetQua(String maChuDe, int diemDatDuoc) {
    soLanLamTheoChuDe[maChuDe] = (soLanLamTheoChuDe[maChuDe] ?? 0) + 1;
    final int diemCu = diemCaoNhatTheoChuDe[maChuDe] ?? 0;
    if (diemDatDuoc > diemCu) {
      diemCaoNhatTheoChuDe[maChuDe] = diemDatDuoc;
    }
    notifyListeners();
  }
}

class ThongKeChuDe {
  static Map<String, int> get soLanLamTheoChuDe =>
      ChuDeViewModel.instance.soLanLamTheoChuDe;
  static Map<String, int> get diemCaoNhatTheoChuDe =>
      ChuDeViewModel.instance.diemCaoNhatTheoChuDe;
  static void ghiNhanKetQua(String maChuDe, int diemDatDuoc) =>
      ChuDeViewModel.instance.ghiNhanKetQua(maChuDe, diemDatDuoc);
}