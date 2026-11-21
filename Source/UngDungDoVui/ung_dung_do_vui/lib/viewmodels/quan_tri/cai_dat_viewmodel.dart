import '../../repositories/cai_dat_repository.dart';

class CaiDatViewModel {
  final CaiDatRepository _repository = CaiDatRepository();

  Future<String> layGiaoDien() {
    return _repository.layGiaoDien();
  }

  Future<void> capNhatGiaoDien(String giaoDien) {
    return _repository.capNhatGiaoDien(giaoDien);
  }
}