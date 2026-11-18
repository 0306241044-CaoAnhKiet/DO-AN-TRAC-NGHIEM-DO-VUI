import 'package:flutter/material.dart';

class ChuDe {
  final String maChuDe;
  final String tenHienThi;
  final String moTa;
  final String doKho;
  final Color mauDoKhoNen;
  final Color mauDoKhoChu;
  final String danhMucLoc;
  final IconData icon;
  final Color mauIconNen;
  final int soCauMacDinh;
  final int thoiGianPhut;

  const ChuDe({
    required this.maChuDe,
    required this.tenHienThi,
    required this.moTa,
    required this.doKho,
    required this.mauDoKhoNen,
    required this.mauDoKhoChu,
    required this.danhMucLoc,
    required this.icon,
    required this.mauIconNen,
    required this.soCauMacDinh,
    required this.thoiGianPhut,
  });
}