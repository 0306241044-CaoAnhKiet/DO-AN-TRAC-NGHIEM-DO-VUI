import 'package:flutter/material.dart';

// Chủ đề dùng cho giao diện
class ChuDe {
  final String id;
  final String tenChuDe;
  final IconData icon;
  final Color mauSac;

  const ChuDe({
    required this.id,
    required this.tenChuDe,
    required this.icon,
    required this.mauSac,
  });
}

// Chủ đề nhận dữ liệu từ API/Backend
class ChuDeModel {
  final int maChuDe;
  final String tenChuDe;
  final String? moTa;
  final String? iconKey;

  ChuDeModel({
    required this.maChuDe,
    required this.tenChuDe,
    this.moTa,
    this.iconKey,
  });

  factory ChuDeModel.fromJson(Map<String, dynamic> json) {
    return ChuDeModel(
      maChuDe: json['maChuDe'] ?? json['MaChuDe'] ?? 0,
      tenChuDe: (json['tenChuDe'] ?? json['TenChuDe'] ?? '').toString(),
      moTa: json['moTa'] ?? json['MoTa'],
      iconKey: json['iconKey'] ?? json['IconKey'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'maChuDe': maChuDe,
      'tenChuDe': tenChuDe,
      'moTa': moTa,
      'iconKey': iconKey,
    };
  }
}
