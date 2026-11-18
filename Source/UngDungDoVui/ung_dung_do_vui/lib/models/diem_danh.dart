class NgayDiemDanh {
  final int ngayThu; // 1 -> 7
  final String nhanHienThi;
  final int diemCoBan;
  final bool laNgayDacBiet;
  bool daDiemDanh;

  NgayDiemDanh({
    required this.ngayThu,
    required this.nhanHienThi,
    this.diemCoBan = 1,
    this.laNgayDacBiet = false,
    this.daDiemDanh = false,
  });

  /// Ngày đặc biệt được nhân đôi (x2) điểm thưởng
  int get diemThucNhan => laNgayDacBiet ? diemCoBan * 2 : diemCoBan;
}