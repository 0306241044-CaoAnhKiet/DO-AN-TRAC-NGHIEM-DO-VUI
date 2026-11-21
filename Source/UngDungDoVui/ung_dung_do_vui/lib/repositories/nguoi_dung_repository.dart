
import '../models/nguoi_dung.dart';
import '../services/api_service.dart';

class NguoiDungRepository {
  final ApiService _apiService;

  NguoiDungRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<Map<String, dynamic>> getDanhSach({
    int page = 1,
    int limit = 20,
    String search = '',
    String status = 'all',
  }) async {
    final data = await _apiService.getDanhSachNguoiDung(
      page: page,
      limit: limit,
      search: search,
      status: status,
    );

    final rawItems = data['items'] as List<dynamic>? ?? [];

    final items = rawItems
        .map((item) => NguoiDung.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();

    return {
      'items': items,
      'page': data['page'] ?? page,
      'limit': data['limit'] ?? limit,
      'total': data['total'] ?? 0,
      'totalPages': data['totalPages'] ?? 0,
    };
  }

  Future<Map<String, dynamic>> getThongKe() {
    return _apiService.getThongKeNguoiDung();
  }

  Future<void> khoa(int maNguoiDung, int? soNgay) {
    return _apiService.khoaNguoiDung(maNguoiDung, soNgay);
  }

  Future<void> moKhoa(int maNguoiDung) {
    return _apiService.moKhoaNguoiDung(maNguoiDung);
  }

  Future<void> xoa(int maNguoiDung) {
    return _apiService.xoaMemNguoiDung(maNguoiDung);
  }
}
