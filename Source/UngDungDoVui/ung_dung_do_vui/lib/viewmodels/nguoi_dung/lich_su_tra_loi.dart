import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/lich_su.dart';
import 'diem_danh_viewmodel.dart';
import '../../config/api_config.dart';

class LichSuTraLoiViewModel extends ChangeNotifier {
  static String get baseUrl => ApiConfig.baseUrl;

  int tabDangChon = 0;
  bool dangTai = false;
  String? loi;

  List<TranDauModel> danhSach = [];

  // Thống kê tổng quan
  int get soLuotThi => danhSach.length;

  // Tổng điểm thay đổi sau các trận (âm/dương)
  int get tongDiem => danhSach.fold(0, (tong, tran) => tong + tran.diemElo);

  int get tongCauDung =>
      danhSach.fold(0, (tong, tran) => tong + tran.soCauDung);

  int get tongSoCau => danhSach.fold(0, (tong, tran) => tong + tran.tongSoCau);

  // Thống kê thắng / thua
  int get soTranThang => danhSach.where((tran) => tran.diemElo > 0).length;

  int get soTranThua => danhSach.where((tran) => tran.diemElo < 0).length;

  // Tỷ lệ thắng
  String get tyLeThang {
    final tongTran = soTranThang + soTranThua;

    if (tongTran == 0) return '0%';

    final tyLe = soTranThang / tongTran * 100;
    return '${tyLe.toStringAsFixed(1)}%';
  }

  DateTime _chiLayNgay(DateTime ngay) {
    return DateTime(ngay.year, ngay.month, ngay.day);
  }

  // Tải lịch sử từ SQL Server thông qua API
  Future<void> taiLichSu() async {
    final token = DiemDanhViewModel.instance.token;

    if (token == null || token.isEmpty) {
      loi = 'Phiên đăng nhập không hợp lệ!';
      notifyListeners();
      return;
    }

    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/api/lich-su'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('API LỊCH SỬ: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 || data['success'] != true) {
        throw Exception(data['message'] ?? 'Không thể tải lịch sử!');
      }

      final List<dynamic> ketQua = data['data'] ?? [];

      danhSach = ketQua.map((item) {
        return TranDauModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      debugPrint('LỖI TẢI LỊCH SỬ: $e');
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  void chonTab(int index) {
    tabDangChon = index;
    notifyListeners();
  }

  // Lịch sử hôm nay
  List<TranDauModel> get danhSachHomNay {
    final homNay = _chiLayNgay(DateTime.now());

    return danhSach.where((tran) {
      final ngay = tran.thoiGianKetThuc;
      return ngay != null && _chiLayNgay(ngay) == homNay;
    }).toList();
  }

  // Lịch sử hôm qua
  List<TranDauModel> get danhSachHomQua {
    final homQua = _chiLayNgay(
      DateTime.now().subtract(const Duration(days: 1)),
    );

    return danhSach.where((tran) {
      final ngay = tran.thoiGianKetThuc;
      return ngay != null && _chiLayNgay(ngay) == homQua;
    }).toList();
  }

  // Lịch sử trước đó
  List<TranDauModel> get danhSachTruocDo {
    final homQua = _chiLayNgay(
      DateTime.now().subtract(const Duration(days: 1)),
    );

    return danhSach.where((tran) {
      final ngay = tran.thoiGianKetThuc;
      return ngay == null || _chiLayNgay(ngay).isBefore(homQua);
    }).toList();
  }

  // Lọc danh sách
  List<TranDauModel> locDanhSach(List<TranDauModel> ds) {
    return ds;
  }
}
