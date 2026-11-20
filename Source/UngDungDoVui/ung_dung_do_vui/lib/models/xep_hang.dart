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
    final data = json as Map;
    return XepHangModel(
      hang: int.tryParse(json['hang']?.toString() ?? '0') ?? 0,
      maNguoiDung: int.tryParse(json['maNguoiDung']?.toString() ?? '0') ?? 0,
      ten: (json['ten'] ?? '').toString(),
      diem: int.tryParse(json['diem']?.toString() ?? '0') ?? 0,
      anhDaiDien: json['anhDaiDien']?.toString(),
      tenCapBac: json['tenCapBac']?.toString() ?? 'Tân thủ',
    );
  }
}