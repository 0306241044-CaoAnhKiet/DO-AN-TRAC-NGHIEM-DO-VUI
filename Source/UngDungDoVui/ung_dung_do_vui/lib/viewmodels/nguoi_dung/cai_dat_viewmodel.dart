
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../dang_nhap/dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/sang_toi.dart';
import 'package:flutter/material.dart';

class CaiDatViewModel extends ChangeNotifier {
  static const String baseUrl = 'http://10.0.2.2:3000';

  bool dangTai = false;
  String? loi;

  Future<void> taiGiaoDien() async {
    final maNguoiDung = DangNhapViewModel.maNguoiDungHienTai;

    if (maNguoiDung == null) return;

    try {
      dangTai = true;
      notifyListeners();

      final response = await http.get(
        Uri.parse('$baseUrl/api/cai-dat/$maNguoiDung'),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final giaoDien = data['data']['giaoDien'];

        appThemeNotifier.value =
            giaoDien == 'Tối' ? ThemeMode.dark : ThemeMode.light;
      } else {
        loi = data['message'] ?? 'Không tải được giao diện';
      }
    } catch (e) {
      loi = 'Không thể kết nối máy chủ';
      debugPrint('Lỗi tải giao diện: $e');
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  Future<bool> capNhatGiaoDien(bool batToi) async {
    final maNguoiDung = DangNhapViewModel.maNguoiDungHienTai;

    if (maNguoiDung == null) return false;

    final giaoDien = batToi ? 'Tối' : 'Sáng';

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/cai-dat/$maNguoiDung'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'giaoDien': giaoDien}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        appThemeNotifier.value =
            batToi ? ThemeMode.dark : ThemeMode.light;
        return true;
      }

      loi = data['message'] ?? 'Không thể lưu giao diện';
      return false;
    } catch (e) {
      loi = 'Không thể kết nối máy chủ';
      debugPrint('Lỗi cập nhật giao diện: $e');
      return false;
    }
  }
}
