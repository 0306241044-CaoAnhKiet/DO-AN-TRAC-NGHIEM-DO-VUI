
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  // Đọc phản hồi JSON an toàn.
  Map<String, dynamic> docPhanHoi(String body) {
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

  // Kiểm tra kết nối Backend.
  Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return docPhanHoi(
          utf8.decode(response.bodyBytes),
        );
      }

      throw Exception(
        'Backend trả về lỗi: ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('Không thể kết nối Backend: $e');
    }
  }

  // Kiểm tra kết nối SQL Server.
  Future<Map<String, dynamic>> testDatabase() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.apiUrl}/test-database'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return docPhanHoi(
          utf8.decode(response.bodyBytes),
        );
      }

      throw Exception(
        'Lỗi kiểm tra Database: ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('Không thể kiểm tra Database: $e');
    }
  }

  // GET dùng chung.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final uri = Uri.parse('${ApiConfig.apiUrl}$path').replace(
      queryParameters: queryParameters,
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 30));

    return docPhanHoi(utf8.decode(response.bodyBytes));
  }

  // POST dùng chung.
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.apiUrl}$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body ?? {}),
        )
        .timeout(const Duration(seconds: 30));

    return docPhanHoi(utf8.decode(response.bodyBytes));
  }

  // PUT dùng chung.
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await http
        .put(
          Uri.parse('${ApiConfig.apiUrl}$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body ?? {}),
        )
        .timeout(const Duration(seconds: 30));

    return docPhanHoi(utf8.decode(response.bodyBytes));
  }

  // DELETE dùng chung.
  Future<Map<String, dynamic>> delete(String path) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.apiUrl}$path'),
        )
        .timeout(const Duration(seconds: 30));

    return docPhanHoi(utf8.decode(response.bodyBytes));
  }

  // Kiểm tra kết quả API.
  void kiemTraThanhCong(
    Map<String, dynamic> data,
    String thongBaoMacDinh,
  ) {
    if (data['success'] != true) {
      throw Exception(data['message'] ?? thongBaoMacDinh);
    }
  }
}
