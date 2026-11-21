import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:ung_dung_do_vui/config/api_config.dart';
import 'package:ung_dung_do_vui/models/chu_de.dart';
import 'package:ung_dung_do_vui/models/xep_hang.dart';

class BangXepHangViewModel {
  static String get baseUrl => '${ApiConfig.baseUrl}/xep-hang';

  int? maNguoiDungHienTai;
  int tabDangChon = 0;
  bool dangTai = false;
  String? thongBaoLoi;

  List<ChuDeModel> _dsChuDe = [];
  List<XepHangModel> _tatCaNguoiChoi = [];

  List<String> get danhMuc => _dsChuDe.map((e) => e.tenChuDe).toList();

  List<XepHangModel> get top3 => _tatCaNguoiChoi.take(3).toList();

  List<XepHangModel> get danhSachXepHang => _tatCaNguoiChoi;

  Future<dynamic> _getJson(String url) async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    }
    throw Exception('Lỗi máy chủ: ${response.statusCode}');
  }

  Future<void> khoiTao({int? maNguoiDung}) async {
    if (maNguoiDung != null) {
      maNguoiDungHienTai = maNguoiDung;
    }
    dangTai = true;
    thongBaoLoi = null;
    try {
      await taiDanhMuc();
      if (_dsChuDe.isNotEmpty) {
        await taiBangXepHang();
      }
    } catch (e) {
      debugPrint('Lỗi khoiTao BXH: $e');
      thongBaoLoi = 'Không thể kết nối đến SQL Server qua API.';
    } finally {
      dangTai = false;
    }
  }

  Future<void> taiDanhMuc() async {
    final body = await _getJson('$baseUrl/danh-muc');
    if (body is Map && body['success'] == true && body['data'] is List) {
      final rawList = body['data'] as List;
      _dsChuDe = rawList
          .map((e) => ChuDeModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      _dsChuDe = [];
    }
  }

  Future<void> taiBangXepHang() async {
    if (_dsChuDe.isEmpty || tabDangChon >= _dsChuDe.length) {
      _tatCaNguoiChoi = [];
      return;
    }

    dangTai = true;
    thongBaoLoi = null;
    try {
      final maChuDe = _dsChuDe[tabDangChon].maChuDe;
      final body = await _getJson('$baseUrl?maChuDe=$maChuDe');
      if (body is Map && body['success'] == true && body['data'] is List) {
        final rawList = body['data'] as List;
        _tatCaNguoiChoi = List.generate(rawList.length, (index) {
          final item = Map<String, dynamic>.from(rawList[index]);
          item['hang'] = index + 1;
          return XepHangModel.fromJson(item);
        });
      } else {
        _tatCaNguoiChoi = [];
      }
    } catch (e) {
      debugPrint('Lỗi taiBangXepHang: $e');
      _tatCaNguoiChoi = [];
      thongBaoLoi = 'Không tải được dữ liệu xếp hạng từ cơ sở dữ liệu.';
    } finally {
      dangTai = false;
    }
  }

  Future<void> chonTab(int index) async {
    if (tabDangChon == index) return;
    tabDangChon = index;
    await taiBangXepHang();
  }
}