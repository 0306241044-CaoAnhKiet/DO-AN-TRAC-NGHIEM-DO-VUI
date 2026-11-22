
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/cau_hoi.dart';

class CauHoiViewModel extends ChangeNotifier {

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
  String get _apiUrl => '${ApiConfig.baseUrl}/api/cau-hoi';



  List<CauHoi> danhSachCauHoi = [];

  
  bool dangTai = false;
  bool dangTaiThem = false;
  String? loi;

 
  int trangHienTai = 1;
  int kichThuocTrang = 20;
  int tongSoCauHoi = 0;
  int tongSoTrang = 0;


  String tuKhoa = '';
  int? maChuDeDangLoc;

  bool get coTheTaiThem => trangHienTai < tongSoTrang;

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
    final status = response.statusCode;

    if (status < 200 || status >= 300) {
      String message = 'Lỗi máy chủ: HTTP $status';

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
    required int pageSize,
    required String search,
    int? maChuDe,
  }) {
    final queryParams = <String, String>{
      'page': page.toString(),
      'pageSize': pageSize.toString(),
    };

    if (search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    if (maChuDe != null) {
      queryParams['maChuDe'] = maChuDe.toString();
    }

    return Uri.parse(_apiUrl).replace(
      queryParameters: queryParams,
    );
  }

  Future<Map<String, dynamic>> _getDanhSach({
    required int page,
    required int pageSize,
    required String search,
    int? maChuDe,
  }) async {
    final uri = _taoUriDanhSach(
      page: page,
      pageSize: pageSize,
      search: search,
      maChuDe: maChuDe,
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 30));

    final data = _kiemTraPhanHoi(response);

    
    final danhSach = data['data'];

    if (danhSach is! List) {
      throw Exception(
        'Backend không trả về danh sách câu hỏi hợp lệ.',
      );
    }

  
    final items = danhSach.map((item) {
      return CauHoi.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();

   
    final pagination = data['pagination'];

    if (pagination is! Map) {
      throw Exception(
        'Backend không trả về thông tin phân trang hợp lệ.',
      );
    }

    return {
      'items': items,
      'pagination': Map<String, dynamic>.from(
        pagination,
      ),
    };
  }

  Future<void> taiDanhSach({
  bool lamMoi = false,
}) async {
  if (_daHuy || dangTai || dangTaiThem) return;

  if (lamMoi) {
    trangHienTai = 1;
    danhSachCauHoi = [];
    tongSoCauHoi = 0;
    tongSoTrang = 0;
  }

  dangTai = true;
  loi = null;

  _notifyListenersSafe();

  try {
    final result = await _getDanhSach(
      page: trangHienTai,
      pageSize: kichThuocTrang,
      search: tuKhoa,
      maChuDe: maChuDeDangLoc,
    );

    if (_daHuy) return;

    final items = result['items'] as List<CauHoi>;

    final pagination =
        result['pagination'] as Map<String, dynamic>;

    danhSachCauHoi = items;

    tongSoCauHoi = int.tryParse(
          pagination['total']?.toString() ?? '',
        ) ??
        0;

    tongSoTrang = int.tryParse(
          pagination['totalPages']?.toString() ?? '',
        ) ??
        0;

    trangHienTai = int.tryParse(
          pagination['page']?.toString() ?? '',
        ) ??
        1;
  } catch (e) {
    if (!_daHuy) {
      loi = e.toString();
    }
  } finally {
    dangTai = false;
    _notifyListenersSafe();
  }
}

  Future<void> timKiem(String keyword) async {
    tuKhoa = keyword.trim();

    await taiDanhSach(lamMoi: true);
  }

  Future<void> locTheoChuDe(int? maChuDe) async {
    maChuDeDangLoc = maChuDe;

    await taiDanhSach(lamMoi: true);
  }

  Future<void> taiTrangTiepTheo() async {
    if (_daHuy ||
    !coTheTaiThem ||
    dangTai ||
    dangTaiThem) {
  return;
}

    dangTaiThem = true;
    loi = null;

    _notifyListenersSafe();

    try {
      final trangMoi = trangHienTai + 1;

      final result = await _getDanhSach(
        page: trangMoi,
        pageSize: kichThuocTrang,
        search: tuKhoa,
        maChuDe: maChuDeDangLoc,
      );
    if (_daHuy) return;
      final items = result['items'] as List<CauHoi>;

      final pagination =
          result['pagination'] as Map<String, dynamic>;

     
      danhSachCauHoi.addAll(items);

      trangHienTai = int.tryParse(
            pagination['page']?.toString() ?? '',
          ) ??
          trangMoi;

      tongSoCauHoi = int.tryParse(
            pagination['total']?.toString() ?? '',
          ) ??
          tongSoCauHoi;

      tongSoTrang = int.tryParse(
            pagination['totalPages']?.toString() ?? '',
          ) ??
          tongSoTrang;
    } catch (e) {
  if (!_daHuy) {
    loi = e.toString();
  }
} finally {
  dangTaiThem = false;
  _notifyListenersSafe();
}
  }


  Future<void> themCauHoi({
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(_apiUrl),
            headers: {
              'Content-Type':
                  'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'maChuDe': maChuDe,
              'noiDungCauHoi': noiDungCauHoi,
              'dapAn': dapAn,
            }),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);

      await taiDanhSach(lamMoi: true);
    } catch (e) {
      throw Exception('Lỗi thêm câu hỏi: $e');
    }
  }


  Future<void> suaCauHoi({
    required int maCauHoi,
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse('$_apiUrl/$maCauHoi'),
            headers: {
              'Content-Type':
                  'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'maChuDe': maChuDe,
              'noiDungCauHoi': noiDungCauHoi,
              'dapAn': dapAn,
            }),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);

      await taiDanhSach(lamMoi: true);
    } catch (e) {
      throw Exception('Lỗi cập nhật câu hỏi: $e');
    }
  }


  Future<void> xoaCauHoi(int maCauHoi) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$_apiUrl/$maCauHoi'),
          )
          .timeout(const Duration(seconds: 30));

      _kiemTraPhanHoi(response);

    
      await taiDanhSach(lamMoi: true);
    } catch (e) {
      throw Exception('Lỗi xóa câu hỏi: $e');
    }
  }
}
