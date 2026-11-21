
import 'api_service.dart';

class TongQuanService {
  final ApiService _api = ApiService();

  // Lấy dữ liệu tổng quan trang chủ.
  Future<Map<String, dynamic>> getTongQuan() async {
    try {
      final data = await _api.get('/tong-quan');

      if (data['success'] == true) {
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
