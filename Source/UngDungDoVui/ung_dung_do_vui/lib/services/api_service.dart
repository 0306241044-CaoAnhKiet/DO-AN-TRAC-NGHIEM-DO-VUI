
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android Emulator: http://10.0.2.2:3000
  // Flutter Windows/Web: http://localhost:3000
  static const String baseUrl = 'http://localhost:3000';

  // =========================================
  // KIỂM TRA KẾT NỐI BACKEND
  // =========================================

  Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return _docPhanHoi(response.body);
      }

      throw Exception('Backend trả về lỗi: ${response.statusCode}');
    } catch (e) {
      throw Exception('Không thể kết nối Backend: $e');
    }
  }

  // =========================================
  // KIỂM TRA KẾT NỐI SQL SERVER
  // =========================================

  Future<Map<String, dynamic>> testDatabase() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/test-database'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return _docPhanHoi(response.body);
      }

      throw Exception('Lỗi kiểm tra Database: ${response.statusCode}');
    } catch (e) {
      throw Exception('Không thể kiểm tra Database: $e');
    }
  }

  // =========================================
  // ĐỌC PHẢN HỒI JSON AN TOÀN
  // =========================================

  Map<String, dynamic> _docPhanHoi(String body) {
    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('Dữ liệu Backend trả về không hợp lệ.');
    } on FormatException {
      if (body.trim().startsWith('<')) {
        throw Exception(
          'Backend trả về HTML thay vì JSON. '
          'Hãy kiểm tra đường dẫn API và Route Backend.',
        );
      }

      throw Exception('Không đọc được phản hồi JSON từ Backend.');
    }
  }

  // =========================================
  // API QUẢN LÝ CHỦ ĐỀ
  // =========================================

  // LẤY DANH SÁCH CHỦ ĐỀ
  Future<List<dynamic>> getDanhSachChuDe() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/chu-de'))
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return data['data'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Không lấy được danh sách chủ đề',
    );
  }

  // THÊM CHỦ ĐỀ
  Future<void> themChuDe(
    String tenChuDe,
    String moTa,
    String iconKey,
  ) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/chu-de'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'TenChuDe': tenChuDe,
            'MoTa': moTa,
            'IconKey': iconKey,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(data['message'] ?? 'Thêm chủ đề thất bại');
    }
  }

  // SỬA CHỦ ĐỀ
  Future<void> suaChuDe(
    int maChuDe,
    String tenChuDe,
    String moTa,
    String iconKey,
  ) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/api/chu-de/$maChuDe'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'TenChuDe': tenChuDe,
            'MoTa': moTa,
            'IconKey': iconKey,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(data['message'] ?? 'Cập nhật chủ đề thất bại');
    }
  }

  // XÓA CHỦ ĐỀ
  Future<void> xoaChuDe(int maChuDe) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/api/chu-de/$maChuDe'),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(data['message'] ?? 'Xóa chủ đề thất bại');
    }
  }

  // =========================================
  // API QUẢN LÝ CÂU HỎI
  // =========================================

  // LẤY DANH SÁCH CÂU HỎI CÓ PHÂN TRANG
  Future<Map<String, dynamic>> getDanhSachCauHoi({
    int page = 1,
    int pageSize = 20,
    String search = '',
    int? maChuDe,
  }) async {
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

    final uri = Uri.parse('$baseUrl/api/cau-hoi').replace(
      queryParameters: queryParams,
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Không thể tải danh sách câu hỏi.',
    );
  }

  // THÊM CÂU HỎI
  Future<void> themCauHoi({
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/cau-hoi'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'maChuDe': maChuDe,
            'noiDungCauHoi': noiDungCauHoi,
            'dapAn': dapAn,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(data['message'] ?? 'Thêm câu hỏi thất bại.');
    }
  }

  // SỬA CÂU HỎI
  Future<void> suaCauHoi({
    required int maCauHoi,
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/api/cau-hoi/$maCauHoi'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'maChuDe': maChuDe,
            'noiDungCauHoi': noiDungCauHoi,
            'dapAn': dapAn,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(data['message'] ?? 'Cập nhật câu hỏi thất bại.');
    }
  }

  // XÓA CÂU HỎI
  Future<void> xoaCauHoi(int maCauHoi) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/api/cau-hoi/$maCauHoi'),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(data['message'] ?? 'Xóa câu hỏi thất bại.');
    }
  }

  // =========================================
  // API QUẢN LÝ TÀI KHOẢN
  // =========================================

  // LẤY DANH SÁCH NGƯỜI DÙNG
  Future<Map<String, dynamic>> getDanhSachNguoiDung({
    int page = 1,
    int limit = 20,
    String search = '',
    String status = 'all',
  }) async {
    final uri = Uri.parse('$baseUrl/api/nguoi-dung').replace(
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
        'search': search,
        'status': status,
      },
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return Map<String, dynamic>.from(data['data']);
    }

    throw Exception(
      data['message'] ?? 'Không thể tải danh sách tài khoản.',
    );
  }

  // THỐNG KÊ NGƯỜI DÙNG
  Future<Map<String, dynamic>> getThongKeNguoiDung() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/nguoi-dung/thong-ke'))
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return Map<String, dynamic>.from(data['data']);
    }

    throw Exception(
      data['message'] ?? 'Không thể tải thống kê tài khoản.',
    );
  }

  // KHÓA NGƯỜI DÙNG
  Future<void> khoaNguoiDung(int maNguoiDung, int? soNgay) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/api/nguoi-dung/$maNguoiDung/khoa'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'soNgay': soNgay}),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return;
    }

    throw Exception(data['message'] ?? 'Không thể khóa tài khoản.');
  }

  // MỞ KHÓA NGƯỜI DÙNG
  Future<void> moKhoaNguoiDung(int maNguoiDung) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/api/nguoi-dung/$maNguoiDung/mo-khoa'),
          headers: {'Content-Type': 'application/json'},
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return;
    }

    throw Exception(data['message'] ?? 'Không thể mở khóa tài khoản.');
  }

  // XÓA MỀM NGƯỜI DÙNG
  Future<void> xoaMemNguoiDung(int maNguoiDung) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/api/nguoi-dung/$maNguoiDung'),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return;
    }

    throw Exception(data['message'] ?? 'Không thể xóa tài khoản.');
  }

  // =========================================
  // API QUẢN LÝ CẤP BẬC
  // =========================================

  // LẤY DANH SÁCH CẤP BẬC
  Future<List<dynamic>> getDanhSachCapBac() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/cap-bac'))
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return data['data'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Không thể tải danh sách cấp bậc.',
    );
  }

  // THÊM CẤP BẬC
  Future<void> themCapBac({
    required String tenCapBac,
    required int diemYeuCau,
    required String iconKey,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/cap-bac'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'TenCapBac': tenCapBac,
            'DiemYeuCau': diemYeuCau,
            'IconKey': iconKey,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Thêm cấp bậc thất bại.',
      );
    }
  }

  // SỬA CẤP BẬC
  Future<void> suaCapBac({
    required int maCapBac,
    required String tenCapBac,
    required int diemYeuCau,
    required String iconKey,
  }) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/api/cap-bac/$maCapBac'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'TenCapBac': tenCapBac,
            'DiemYeuCau': diemYeuCau,
            'IconKey': iconKey,
          }),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Cập nhật cấp bậc thất bại.',
      );
    }
  }

  // XÓA CẤP BẬC
  Future<void> xoaCapBac(int maCapBac) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/api/cap-bac/$maCapBac'),
        )
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        data['success'] != true) {
      throw Exception(
        data['message'] ?? 'Xóa cấp bậc thất bại.',
      );
    }
  }
  // Lấy giao diện hiện tại
Future<String> getGiaoDien() async {
  try {
    final response = await http
        .get(Uri.parse('$baseUrl/api/cai-dat'))
        .timeout(const Duration(seconds: 15));

    final data = _docPhanHoi(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final thongTin = data['data'];

      final giaoDien = thongTin['GiaoDien']?.toString() ?? 'Sáng';

      return giaoDien;
    }

    throw Exception(data['message'] ?? 'Không thể lấy cài đặt.');
  } catch (e) {
    throw Exception('Lỗi lấy giao diện: $e');
  }
}

// Lưu giao diện mới
Future<void> capNhatGiaoDien(String giaoDien) async {
  try {
    final response = await http
        .put(
          Uri.parse('$baseUrl/api/cai-dat/giao-dien'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'GiaoDien': giaoDien,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = _docPhanHoi(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      return;
    }

    throw Exception(data['message'] ?? 'Không thể lưu cài đặt.');
  } catch (e) {
    throw Exception('Lỗi cập nhật giao diện: $e');
  }
}
// =========================================
// API TỔNG QUAN TRANG CHỦ
// =========================================

Future<Map<String, dynamic>> getTongQuan() async {
  try {
    final response = await http
        .get(Uri.parse('$baseUrl/api/tong-quan'))
        .timeout(const Duration(seconds: 30));

    final data = _docPhanHoi(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        data['success'] == true) {
      return Map<String, dynamic>.from(data['data']);
    }

    throw Exception(
      data['message'] ?? 'Không thể tải dữ liệu tổng quan.',
    );
  } catch (e) {
    throw Exception('Lỗi lấy dữ liệu tổng quan: $e');
  }
}
}
