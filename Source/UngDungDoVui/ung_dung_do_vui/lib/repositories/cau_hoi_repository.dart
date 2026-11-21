import '../models/cau_hoi.dart';
import '../services/cau_hoi_service.dart';

class CauHoiRepository {
  final CauHoiService apiService;

  CauHoiRepository({CauHoiService? apiService})
      : apiService = apiService ?? CauHoiService();

  Future<Map<String, dynamic>> getDanhSach({
    int page = 1,
    int pageSize = 20,
    String search = '',
    int? maChuDe,
  }) async {
    final result = await apiService.getDanhSachCauHoi(
      page: page,
      pageSize: pageSize,
      search: search,
      maChuDe: maChuDe,
    );

    final danhSach = (result['data'] as List<dynamic>? ?? [])
        .map(
          (item) => CauHoi.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();

    return {
      'items': danhSach,
      'pagination': Map<String, dynamic>.from(
        result['pagination'] ?? {},
      ),
    };
  }

  Future<void> them({
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) {
    return apiService.themCauHoi(
      maChuDe: maChuDe,
      noiDungCauHoi: noiDungCauHoi,
      dapAn: dapAn,
    );
  }

  Future<void> sua({
    required int maCauHoi,
    required int maChuDe,
    required String noiDungCauHoi,
    required List<Map<String, dynamic>> dapAn,
  }) {
    return apiService.suaCauHoi(
      maCauHoi: maCauHoi,
      maChuDe: maChuDe,
      noiDungCauHoi: noiDungCauHoi,
      dapAn: dapAn,
    );
  }

  Future<void> xoa(int maCauHoi) {
    return apiService.xoaCauHoi(maCauHoi);
  }
}
class ThongKeCauHoi {
  final int tongSoCauHoi;

  ThongKeCauHoi({
    required this.tongSoCauHoi,
  });

  factory ThongKeCauHoi.fromJson(Map<String, dynamic> json) {
    return ThongKeCauHoi(
      tongSoCauHoi:
          int.tryParse(json['tongSoCauHoi']?.toString() ?? '') ?? 0,
    );
  }
}