import '../models/nguoi_dung.dart';
import '../models/chu_de.dart';
import '../models/cau_hoi.dart';
import '../services/api_service.dart';

class TongQuanRepository {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getTongQuan() async {
    final data = await _apiService.getTongQuan();

    final taiKhoan = ThongKeNguoiDung.fromJson(data);
    final chuDe = ThongKeChuDe.fromJson(data);
    final cauHoi = ThongKeCauHoi.fromJson(data);

    return {
      'tongSoTaiKhoan': taiKhoan.tongSoTaiKhoan,
      'tongSoChuDe': chuDe.tongSoChuDe,
      'tongSoCauHoi': cauHoi.tongSoCauHoi,
    };
  }
}