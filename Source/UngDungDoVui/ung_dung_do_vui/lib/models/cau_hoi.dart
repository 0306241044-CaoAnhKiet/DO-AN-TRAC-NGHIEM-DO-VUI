import 'dap_an.dart';

class CauHoi {
  final String id;
  final String chuDeId;
  final String tenChuDe;
  final String noiDung;
  final String? hinhAnhUrl;
  final int diemThuong;
  final List<DapAn> danhSachDapAn;
  final String maDapAnDung;
  final String goiY;

  const CauHoi({
    required this.id,
    required this.chuDeId,
    required this.tenChuDe,
    required this.noiDung,
    this.hinhAnhUrl,
    this.diemThuong = 100,
    required this.danhSachDapAn,
    required this.maDapAnDung,
    this.goiY = 'Hãy đọc kỹ câu hỏi và loại trừ các đáp án không liên quan.',
  });
}