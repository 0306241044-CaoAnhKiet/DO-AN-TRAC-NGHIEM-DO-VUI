class NgayDiemDanh {
  final int ngayThu; // 1 -> 7
  final int diemThuong;
  bool daNhan;
  final bool laNgayDacBiet;

  NgayDiemDanh({
    required this.ngayThu,
    required this.diemThuong,
    this.daNhan = false,
    this.laNgayDacBiet = false,
  });
}