class XepHangModel {
  final int hang;
  final int maNguoiDung;
  final String ten;
  final int diem;
  final String? anhDaiDien;
  final String? tenCapBac;

  XepHangModel({
    required this.hang,
    required this.maNguoiDung,
    required this.ten,
    required this.diem,
    this.anhDaiDien,
    this.tenCapBac,
  });

  factory XepHangModel.fromJson(dynamic json) {
    final data = Map<String, dynamic>.from(json as Map);
    return XepHangModel(
      hang: int.tryParse(data['hang']?.toString() ?? '0') ?? 0,
      maNguoiDung: int.tryParse(
            // <--- SỬA: bắt thêm key 'id' phòng trường hợp API trả về tên này
            (data['maNguoiDung'] ?? data['MaNguoiDung'] ?? data['id'] ?? '0')
                .toString(),
          ) ??
          0,
      ten: (data['ten'] ?? '').toString(),
      diem: int.tryParse(data['diem']?.toString() ?? '0') ?? 0,
      anhDaiDien: data['anhDaiDien']?.toString(),
      tenCapBac: data['tenCapBac']?.toString() ?? 'Tân thủ',
    );
  }
}