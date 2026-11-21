
import 'package:flutter/material.dart';
import '../../../repositories/tong_quan_repository.dart';

class TongQuanViewModel extends ChangeNotifier {
  final TongQuanRepository _repository = TongQuanRepository();

  Map<String, dynamic>? tongQuan;

  bool dangTai = false;
  String? loi;
Future<void> taiDuLieu({bool lamMoi = false}) async {
  if (dangTai && !lamMoi) return;

  dangTai = true;
  loi = null;
  notifyListeners();

  try {
    tongQuan = await _repository.getTongQuan();
  } catch (e) {
    loi = e.toString().replaceFirst('Exception: ', '');
  } finally {
    dangTai = false;
    notifyListeners();
  }
}

  int get tongSoTaiKhoan =>
      int.tryParse(tongQuan?['tongSoTaiKhoan']?.toString() ?? '') ?? 0;

  int get tongSoChuDe =>
      int.tryParse(tongQuan?['tongSoChuDe']?.toString() ?? '') ?? 0;

  int get tongSoCauHoi =>
      int.tryParse(tongQuan?['tongSoCauHoi']?.toString() ?? '') ?? 0;
}
