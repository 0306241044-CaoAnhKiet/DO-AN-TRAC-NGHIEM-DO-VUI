import 'dap_an.dart';

class CauHoi {
  final int maCauHoi;
  final String maChuDe;
  final String noiDung;
  final int diemThuong;
  final String? hinhAnh;
  final String goiY;
  final List<DapAn> danhSachDapAn;

  const CauHoi({
    required this.maCauHoi,
    required this.maChuDe,
    required this.noiDung,
    this.diemThuong = 100,
    this.hinhAnh,
    this.goiY = 'Hãy đọc kỹ câu hỏi và loại trừ các phương án sai.',
    required this.danhSachDapAn,
  });

  int get indexDapAnDung =>
      danhSachDapAn.indexWhere((dapAn) => dapAn.laDapAnDung);
}