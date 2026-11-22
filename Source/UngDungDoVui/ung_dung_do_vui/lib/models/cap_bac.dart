class CapBac {
  final int maCapBac;
  final String tenCapBac;
  final int diemYeuCau;
  final String iconKey;

  const CapBac({
    required this.maCapBac,
    required this.tenCapBac,
    required this.diemYeuCau,
    required this.iconKey,
  });

  factory CapBac.fromJson(Map<String, dynamic> json) {
    return CapBac(
      maCapBac: (json['MaCapBac'] as num).toInt(),
      tenCapBac: (json['TenCapBac'] ?? '').toString(),
      diemYeuCau: (json['DiemYeuCau'] as num).toInt(),
      iconKey: (json['IconKey'] ?? 'stars').toString(),
    );
  }
}
