
import '../models/chu_de.dart';
import '../services/chu_de_service.dart';

class ChuDeRepository {
  final ChuDeService  apiService;

  ChuDeRepository({ChuDeService ? apiService})
      : apiService = apiService ?? ChuDeService ();

  Future<List<ChuDe>> getDanhSach() async {
    final result = await apiService.getDanhSachChuDe();

    return result
        .map((item) => ChuDe.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
  }

  Future<void> them(
    String tenChuDe,
    String moTa,
    String iconKey,
  ) {
    return apiService.themChuDe(
      tenChuDe,
      moTa,
      iconKey,
    );
  }

  Future<void> sua(
    int maChuDe,
    String tenChuDe,
    String moTa,
    String iconKey,
  ) {
    return apiService.suaChuDe(
      maChuDe,
      tenChuDe,
      moTa,
      iconKey,
    );
  }

  Future<void> xoa(int maChuDe) {
    return apiService.xoaChuDe(maChuDe);
  }
}
