import '../../models/cap_bac.dart';
import '../../models/nguoi_dung.dart';
import '../../repositories/cap_bac_repository.dart';

class CapBacViewModel {
  final CapBacRepository _repository;
  CapBacViewModel({CapBacRepository? repository}) : _repository = repository ?? CapBacRepository();

  Future<List<CapBac>> layDanhSachCapBac() => _repository.layDanhSachCapBac();
  Future<CapBac> themCapBac(String ten, int diem, String iconKey) => _repository.themCapBac(ten, diem, iconKey);
  Future<CapBac> suaCapBac(int id, String ten, int diem, String iconKey) => _repository.suaCapBac(id, ten, diem, iconKey);
  Future<void> xoaCapBac(int id) => _repository.xoaCapBac(id);
  Future<List<NguoiDung>> layDanhSachNguoiDung() => _repository.layDanhSachNguoiDung();
  Future<void> capNhatDiem(int id, int diem) => _repository.capNhatDiem(id, diem);
  Future<int> resetMuaMoi() => _repository.resetMuaMoi();
}
