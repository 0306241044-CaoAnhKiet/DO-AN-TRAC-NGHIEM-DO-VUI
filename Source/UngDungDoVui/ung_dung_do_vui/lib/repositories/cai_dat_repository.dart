import '../services/api_service.dart';

class CaiDatRepository {
  Future<String> layGiaoDien() async {
    return await ApiService().getGiaoDien();
  }

  Future<void> capNhatGiaoDien(String giaoDien) async {
    await ApiService().capNhatGiaoDien(giaoDien);
  }
}