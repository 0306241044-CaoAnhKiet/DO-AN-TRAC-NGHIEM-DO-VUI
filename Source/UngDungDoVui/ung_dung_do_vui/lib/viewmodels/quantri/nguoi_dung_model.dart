
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../models/nguoi_dung.dart';

class NguoiDungViewModel extends ChangeNotifier {


  String get _apiUrl =>
      '${ApiConfig.baseUrl}/api/nguoi-dung';


  List<NguoiDung> danhSach = [];

  bool dangTai = false;
  String? loi;

  int trangHienTai = 1;
  int tongSo = 0;
  int tongSoTrang = 0;

  final int soLuongMoiTrang = 20;

  
  String tuKhoa = '';
  String trangThaiLoc = 'all';

  int tongTaiKhoan = 0;
  int dangHoatDong = 0;
  int dangBiKhoa = 0;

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



  Map<String, dynamic> _kiemTraPhanHoi(
    http.Response response,
  ) {
    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      String message =
          'Lỗi máy chủ: HTTP ${response.statusCode}';

      try {
        final data = _docPhanHoi(
          utf8.decode(response.bodyBytes),
        );

        message =
            data['message']?.toString() ?? message;
      } catch (_) {}

      throw Exception(message);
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

    return data;
  }


  Uri _taoUriDanhSach({
    required int page,
    required int limit,
    required String search,
    required String status,
  }) {
    return Uri.parse(_apiUrl).replace(
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
        'search': search,
        'status': status,
      },
    );
  }

 

  Future<Map<String, dynamic>> _getDanhSach({
    required int page,
    required int limit,
    required String search,
    required String status,
  }) async {
    final uri = _taoUriDanhSach(
      page: page,
      limit: limit,
      search: search,
      status: status,
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 30));

    final data = _kiemTraPhanHoi(response);


    final ketQua = data['data'];

    if (ketQua is! Map) {
      throw Exception(
        'Backend không trả về dữ liệu người dùng hợp lệ.',
      );
    }

    final result = Map<String, dynamic>.from(ketQua);

    final danhSachJson = result['items'];

    if (danhSachJson is! List) {
      throw Exception(
        'Backend không trả về danh sách tài khoản hợp lệ.',
      );
    }

  
    final items = danhSachJson.map((item) {
      return NguoiDung.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();

    return {
      'items': items,
      'page': _docSo(result['page'], 1),
      'total': _docSo(result['total'], 0),
      'totalPages': _docSo(result['totalPages'], 0),
    };
  }

  

  int _docSo(dynamic value, int macDinh) {
    if (value == null) return macDinh;

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? macDinh;
  }

  

  Future<void> taiDanhSach({int? page}) async {
    if (dangTai) return;

    if (page != null) {
      trangHienTai = page;
    }

    dangTai = true;
    loi = null;

    notifyListeners();

    try {
      final result = await _getDanhSach(
        page: trangHienTai,
        limit: soLuongMoiTrang,
        search: tuKhoa,
        status: trangThaiLoc,
      );

      danhSach = result['items'] as List<NguoiDung>;

      trangHienTai = result['page'] as int;
      tongSo = result['total'] as int;
      tongSoTrang = result['totalPages'] as int;
    } catch (e) {
      loi = e.toString();
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  

  Future<void> taiThongKe() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_apiUrl/thong-ke'),
          )
          .timeout(const Duration(seconds: 30));

      final data = _kiemTraPhanHoi(response);

      final ketQua = data['data'];

      if (ketQua is! Map) {
        throw Exception(
          'Backend không trả về dữ liệu thống kê hợp lệ.',
        );
      }

      final thongKe =
          Map<String, dynamic>.from(ketQua);

      tongTaiKhoan = _docSo(
        thongKe['total'],
        0,
      );

      dangHoatDong = _docSo(
        thongKe['active'],
        0,
      );

      dangBiKhoa = _docSo(
        thongKe['locked'],
        0,
      );

      notifyListeners();
    } catch (e) {
      loi = e.toString();
      notifyListeners();
    }
  }


  Future<void> taiTatCa() async {
    await Future.wait([
      taiDanhSach(page: 1),
      taiThongKe(),
    ]);
  }


  Future<void> timKiem(String value) async {
    tuKhoa = value.trim();

    await taiDanhSach(page: 1);
  }


  Future<void> locTrangThai(String value) async {
    trangThaiLoc = value;

    await taiDanhSach(page: 1);
  }


  Future<bool> khoaTaiKhoan(
    int id,
    int? soNgay,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_apiUrl/$id/khoa'),
            headers: {
              'Content-Type':
                  'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'soNgay': soNgay,
            }),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);

      await taiTatCa();

      return true;
    } catch (e) {
      loi = e.toString();
      notifyListeners();

      return false;
    }
  }

  Future<bool> moKhoaTaiKhoan(int id) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_apiUrl/$id/mo-khoa'),
            headers: {
              'Content-Type':
                  'application/json; charset=UTF-8',
            },
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);

      await taiTatCa();

      return true;
    } catch (e) {
      loi = e.toString();
      notifyListeners();

      return false;
    }
  }


  Future<bool> xoaTaiKhoan(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_apiUrl/$id'),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);

      await taiTatCa();

      return true;
    } catch (e) {
      loi = e.toString();
      notifyListeners();

      return false;
    }
  }
}
