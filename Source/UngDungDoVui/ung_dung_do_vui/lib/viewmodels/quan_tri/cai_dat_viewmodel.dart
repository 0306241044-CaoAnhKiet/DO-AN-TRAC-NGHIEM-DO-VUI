
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../config/theme_manager.dart';

class CaiDatViewModel {
  static const Duration _timeout = Duration(seconds: 30);

  String get _apiUrl => '${ApiConfig.baseUrl}/api/cai-dat';

  Map<String, dynamic> _docPhanHoi(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return {};
    }

    final String body = utf8.decode(response.bodyBytes);
    final dynamic decoded = jsonDecode(body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Dữ liệu Backend trả về không hợp lệ.');
    }

    return decoded;
  }

  Map<String, dynamic> _kiemTraPhanHoi(http.Response response) {
    final data = _docPhanHoi(response);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Yêu cầu API thất bại.',
      );
    }

    return data;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
      };



  Future<String> layGiaoDien() async {
    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(_timeout);

      final data = _kiemTraPhanHoi(response);

      final thongTin = data['data'];

      final String giaoDien = thongTin is Map
          ? thongTin['GiaoDien']?.toString() ?? 'Sáng'
          : 'Sáng';

      themeModeNotifier.value =
          giaoDien == 'Tối' ? ThemeMode.dark : ThemeMode.light;

      return giaoDien;
    } catch (e) {
      throw Exception(
        'Lỗi lấy giao diện: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }
  }


  Future<void> capNhatGiaoDien(String giaoDien) async {
    try {
    
      final response = await http
          .put(
            Uri.parse('$_apiUrl/giao-dien'),
            headers: _headers,
            body: jsonEncode({
              'GiaoDien': giaoDien,
            }),
          )
          .timeout(_timeout);

      _kiemTraPhanHoi(response);

      
      themeModeNotifier.value =
          giaoDien == 'Tối' ? ThemeMode.dark : ThemeMode.light;
    } catch (e) {
      throw Exception(
        'Lỗi cập nhật giao diện: ${e.toString().replaceFirst('Exception: ', '')}',
      );
    }
  }
}
