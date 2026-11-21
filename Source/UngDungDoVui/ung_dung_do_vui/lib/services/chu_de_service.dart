
import '../../services/api_service.dart';

class ChuDeService {
  final ApiService _api = ApiService();

  // Lấy danh sách chủ đề.
  Future<List<dynamic>> getDanhSachChuDe() async {
    final data = await _api.get('/chu-de');

    if (data['success'] == true && data['data'] is List) {
      return data['data'] as List<dynamic>;
    }

    throw Exception(
      data['message'] ?? 'Không lấy được danh sách chủ đề',
    );
  }

  // Thêm chủ đề.
  Future<void> themChuDe(
    String tenChuDe,
    String moTa,
    String iconKey,
  ) async {
    final data = await _api.post(
      '/chu-de',
      body: {
        'TenChuDe': tenChuDe,
        'MoTa': moTa,
        'IconKey': iconKey,
      },
    );

    _api.kiemTraThanhCong(data, 'Thêm chủ đề thất bại');
  }

  // Sửa chủ đề.
  Future<void> suaChuDe(
    int maChuDe,
    String tenChuDe,
    String moTa,
    String iconKey,
  ) async {
    final data = await _api.put(
      '/chu-de/$maChuDe',
      body: {
        'TenChuDe': tenChuDe,
        'MoTa': moTa,
        'IconKey': iconKey,
      },
    );

    _api.kiemTraThanhCong(data, 'Cập nhật chủ đề thất bại');
  }

  // Xóa chủ đề.
  Future<void> xoaChuDe(int maChuDe) async {
    final data = await _api.delete('/chu-de/$maChuDe');

    _api.kiemTraThanhCong(data, 'Xóa chủ đề thất bại');
  }
}
