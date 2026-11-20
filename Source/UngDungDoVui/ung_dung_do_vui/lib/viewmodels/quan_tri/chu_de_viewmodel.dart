
import 'package:ung_dung_do_vui/models/chu_de.dart';
import 'package:ung_dung_do_vui/repositories/chu_de_repository.dart';

class ChuDeViewModel {
  final ChuDeRepository repository;

  ChuDeViewModel({ChuDeRepository? repository})
      : repository = repository ?? ChuDeRepository();

  Future<List<ChuDe>> layDanhSachChuDe() {
    return repository.getDanhSach();
  }

Future<void> themChuDe(
  String tenChuDe,
  String moTa,
  String iconKey,
) {
  return repository.them(
    tenChuDe,
    moTa,
    iconKey,
  );
}

Future<void> suaChuDe(
  int maChuDe,
  String tenChuDe,
  String moTa,
  String iconKey,
) {
  return repository.sua(
    maChuDe,
    tenChuDe,
    moTa,
    iconKey,
  );
}


  Future<void> xoaChuDe(int maChuDe) {
    return repository.xoa(maChuDe);
  }
}