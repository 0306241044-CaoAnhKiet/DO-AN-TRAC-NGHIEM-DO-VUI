
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/chu_de.dart';

class ChuDeViewModel extends ChangeNotifier {

  String get _apiUrl => '${ApiConfig.baseUrl}/api/chu-de';


  Map<String, dynamic> _docPhanHoi(String body) {
    if (body.trim().isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception(
        'Dữ liệu Backend không đúng định dạng.',
      );
    } on FormatException {
      throw Exception(
        'Backend không trả về JSON hợp lệ. '
        'Hãy kiểm tra API Node.js.',
      );
    }
  }


  void _kiemTraPhanHoi(http.Response response) {
    final status = response.statusCode;

    if (status < 200 || status >= 300) {
      String message = 'Lỗi máy chủ: HTTP $status';

      try {
        final data = _docPhanHoi(
          utf8.decode(response.bodyBytes),
        );

        message = data['message']?.toString() ?? message;
      } catch (_) {}

      throw Exception(message);
    }

    if (response.bodyBytes.isEmpty) {
      return;
    }

    final data = _docPhanHoi(
      utf8.decode(response.bodyBytes),
    );

    if (data['success'] == false) {
      throw Exception(
        data['message']?.toString() ??
            'Thao tác không thành công.',
      );
    }
  }


  Future<List<ChuDe>> layDanhSachChuDe() async {
    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        _kiemTraPhanHoi(response);
      }

      final data = _docPhanHoi(
        utf8.decode(response.bodyBytes),
      );

      if (data['success'] == false) {
        throw Exception(
          data['message'] ??
              'Không thể tải danh sách chủ đề.',
        );
      }

      final danhSach = data['data'];

      if (danhSach is! List) {
        throw Exception(
          'Backend không trả về danh sách chủ đề hợp lệ.',
        );
      }

      return danhSach.map((item) {
        return ChuDe.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    } catch (e) {
      throw Exception(
        'Lỗi tải danh sách chủ đề: $e',
      );
    }
  }


  Future<void> themChuDe(
    String tenChuDe,
    String moTa,
    String iconKey,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type':
                  'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'TenChuDe': tenChuDe,
              'MoTa': moTa,
              'IconKey': iconKey,
            }),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);
    } catch (e) {
      throw Exception('Lỗi thêm chủ đề: $e');
    }
  }


  Future<void> suaChuDe(
    int maChuDe,
    String tenChuDe,
    String moTa,
    String iconKey,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_apiUrl/$maChuDe'),
            headers: {
              'Content-Type':
                  'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'TenChuDe': tenChuDe,
              'MoTa': moTa,
              'IconKey': iconKey,
            }),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);
    } catch (e) {
      throw Exception('Lỗi cập nhật chủ đề: $e');
    }
  }


  Future<void> xoaChuDe(int maChuDe) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_apiUrl/$maChuDe'),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);
    } catch (e) {
      throw Exception('Lỗi xóa chủ đề: $e');
    }
  }
}
