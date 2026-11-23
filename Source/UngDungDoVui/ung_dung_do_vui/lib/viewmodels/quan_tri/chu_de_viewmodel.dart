import 'package:flutter/material.dart';

// Chủ đề dùng cho giao diện
class ChuDe {
  final int maChuDe;
  final String id;
  final String tenChuDe;
  final IconData icon;
  final Color mauSac;

  final String moTa;
  final String iconKey;
  final int soLuongCauHoi;

  const ChuDe({
    this.maChuDe = 0,
    this.id = '',
    required this.tenChuDe,
    this.icon = Icons.category_outlined,
    this.mauSac = Colors.blue,
    this.moTa = '',
    this.iconKey = 'park_outlined',
    this.soLuongCauHoi = 0,
  });

  factory ChuDe.fromJson(Map<String, dynamic> json) {
    return ChuDe(
      maChuDe:
          int.tryParse((json['maChuDe'] ?? json['MaChuDe'] ?? '').toString()) ??
          0,

      id: (json['id'] ?? json['ID'] ?? json['maChuDe'] ?? json['MaChuDe'] ?? '')
          .toString(),

      tenChuDe: (json['tenChuDe'] ?? json['TenChuDe'] ?? '').toString(),

      moTa: (json['moTa'] ?? json['MoTa'] ?? '').toString(),

      iconKey: (json['iconKey'] ?? json['IconKey'] ?? 'park_outlined')
          .toString(),

      soLuongCauHoi:
          int.tryParse(
            (json['soLuongCauHoi'] ?? json['SoLuongCauHoi'] ?? '').toString(),
          ) ??
          0,
    );
  }
}

// Chủ đề nhận dữ liệu từ API/Backend
class ChuDeModel {
  final int maChuDe;
  final String tenChuDe;
  final String? moTa;
  final String? iconKey;
  final int soLuongCauHoi;

  ChuDeModel({
    required this.maChuDe,
    required this.tenChuDe,
    this.moTa,
    this.iconKey,
    this.soLuongCauHoi = 0,
  });

  factory ChuDeModel.fromJson(Map<String, dynamic> json) {
    return ChuDeModel(
      maChuDe:
          int.tryParse((json['maChuDe'] ?? json['MaChuDe'] ?? '').toString()) ??
          0,
      tenChuDe: (json['tenChuDe'] ?? json['TenChuDe'] ?? '').toString(),
      moTa: (json['moTa'] ?? json['MoTa'])?.toString(),
      iconKey: (json['iconKey'] ?? json['IconKey'])?.toString(),
      soLuongCauHoi:
          int.tryParse(
            (json['soLuongCauHoi'] ?? json['SoLuongCauHoi'] ?? '').toString(),
          ) ??
          0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'maChuDe': maChuDe,
      'tenChuDe': tenChuDe,
      'moTa': moTa,
      'iconKey': iconKey,
      'soLuongCauHoi': soLuongCauHoi,
    };
  }
}

// Thống kê chủ đề
class ThongKeChuDe {
  final int tongSoChuDe;

  ThongKeChuDe({required this.tongSoChuDe});

  factory ThongKeChuDe.fromJson(Map<String, dynamic> json) {
    return ThongKeChuDe(
      tongSoChuDe: int.tryParse(json['tongSoChuDe']?.toString() ?? '') ?? 0,
    );
  }
}
