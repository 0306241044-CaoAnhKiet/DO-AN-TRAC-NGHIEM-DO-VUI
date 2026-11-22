
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../models/cap_bac.dart';
import '../../../models/nguoi_dung.dart';

class CapBacViewModel extends ChangeNotifier {
    bool _daHuy = false;

  void _notifyListenersSafe() {
    if (!_daHuy) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _daHuy = true;
    super.dispose();
  }
  static const Duration _timeout = Duration(seconds: 30);

  String get _apiUrl => '${ApiConfig.baseUrl}/api/cap-bac';

  bool dangTai = false;
  String? loi;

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
        data['message'] ??
            'Yêu cầu API thất bại (${response.statusCode}).',
      );
    }

    return data;
  }


  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
      };


  Future<List<CapBac>> layDanhSachCapBac() async {
    dangTai = true;
    loi = null;
    _notifyListenersSafe();

    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(_timeout);

      final data = _kiemTraPhanHoi(response);
      final List<dynamic> danhSach = data['data'] as List<dynamic>;

      return danhSach
          .map((e) => CapBac.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      dangTai = false;
      _notifyListenersSafe();
    }
  }


  Future<CapBac> themCapBac(
    String ten,
    int diem,
    String iconKey,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: _headers,
            body: jsonEncode({
              'TenCapBac': ten,
              'DiemYeuCau': diem,
              'IconKey': iconKey,
            }),
          )
          .timeout(_timeout);

      final data = _kiemTraPhanHoi(response);

      return CapBac.fromJson(
        Map<String, dynamic>.from(data['data']),
      );
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    }
  }


  Future<CapBac> suaCapBac(
    int id,
    String ten,
    int diem,
    String iconKey,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_apiUrl/$id'),
            headers: _headers,
            body: jsonEncode({
              'TenCapBac': ten,
              'DiemYeuCau': diem,
              'IconKey': iconKey,
            }),
          )
          .timeout(_timeout);

      final data = _kiemTraPhanHoi(response);

      return CapBac.fromJson(
        Map<String, dynamic>.from(data['data']),
      );
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    }
  }


  Future<void> xoaCapBac(int id) async {
    try {
      final response = await http
          .delete(Uri.parse('$_apiUrl/$id'))
          .timeout(_timeout);

      _kiemTraPhanHoi(response);
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    }
  }


  Future<List<NguoiDung>> layDanhSachNguoiDung() async {
    try {
      final response = await http
          .get(Uri.parse('$_apiUrl/nguoi-dung'))
          .timeout(_timeout);

      final data = _kiemTraPhanHoi(response);
      final List<dynamic> danhSach = data['data'] as List<dynamic>;

      return danhSach
          .map((e) => NguoiDung.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    }
  }


  Future<void> capNhatDiem(int id, int diem) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_apiUrl/nguoi-dung/$id/diem'),
            headers: _headers,
            body: jsonEncode({
              'DiemSo': diem,
            }),
          )
          .timeout(_timeout);

      _kiemTraPhanHoi(response);
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    }
  }


  Future<int> resetMuaMoi() async {
    try {
      final response = await http
          .post(
            Uri.parse('$_apiUrl/reset-mua-moi'),
          )
          .timeout(_timeout);

      final data = _kiemTraPhanHoi(response);

      final ketQua = data['data'] as Map<String, dynamic>;

      return (ketQua['soNguoiDungDaReset'] as num).toInt();
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    }
  }
}
