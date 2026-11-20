class ChuDeModel {
  final int maChuDe;
  final String tenChuDe;
  final String? moTa;
  final String? iconKey;

  ChuDeModel({
    required this.maChuDe,
    required this.tenChuDe,
    this.moTa,
    this.iconKey,
  });

  factory ChuDeModel.fromJson(Map<String, dynamic> json) {
    return ChuDeModel(
      maChuDe: json['maChuDe'] ?? json['MaChuDe'] ?? 0,
      tenChuDe: (json['tenChuDe'] ?? json['TenChuDe'] ?? '').toString(),
      moTa: json['moTa'] ?? json['MoTa'],
      iconKey: json['iconKey'] ?? json['IconKey'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'maChuDe': maChuDe,
      'tenChuDe': tenChuDe,
      'moTa': moTa,
      'iconKey': iconKey,
    };
  }
}