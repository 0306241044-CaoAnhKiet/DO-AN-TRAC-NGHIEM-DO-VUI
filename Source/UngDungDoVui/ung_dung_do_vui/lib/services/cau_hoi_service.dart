
import 'api_service.dart';

class CauHoiService {
  final ApiService _api = ApiService();

  // Lấy danh sách câu hỏi có phân trang.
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

    final data = await _api.get(
      '/cau-hoi',
      queryParameters: queryParams,
    );

    if (data['success'] == true) {
      return data;
    }

    throw Exception(
      data['message'] ?? 'Không thể tải danh sách câu hỏi.',
    );
  }

  // Thêm câu hỏi.
  Future<void> themCauHoi({
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    final data = await _api.post(
      '/cau-hoi',
      body: {
        'maChuDe': maChuDe,
        'noiDungCauHoi': noiDungCauHoi,
        'dapAn': dapAn,
      },
    );

    _api.kiemTraThanhCong(data, 'Thêm câu hỏi thất bại.');
  }

  // Sửa câu hỏi.
  Future<void> suaCauHoi({
    required int maCauHoi,
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) async {
    final data = await _api.put(
      '/cau-hoi/$maCauHoi',
      body: {
        'maChuDe': maChuDe,
        'noiDungCauHoi': noiDungCauHoi,
        'dapAn': dapAn,
      },
    );

    _api.kiemTraThanhCong(data, 'Cập nhật câu hỏi thất bại.');
  }

  // Xóa câu hỏi.
  Future<void> xoaCauHoi(int maCauHoi) async {
    final data = await _api.delete('/cau-hoi/$maCauHoi');

    _api.kiemTraThanhCong(data, 'Xóa câu hỏi thất bại.');
  }
}
