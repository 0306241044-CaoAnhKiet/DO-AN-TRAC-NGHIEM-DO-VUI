class DapAn {
  final String maDapAn;
  final String kyHieu;
  final String noiDung;
  final bool laDapAnDung;

  const DapAn({
    required this.maDapAn,
    this.kyHieu = 'A',
    required this.noiDung,
    this.laDapAnDung = false,
  });

  DapAn copyWith({
    String? maDapAn,
    String? kyHieu,
    String? noiDung,
    bool? laDapAnDung,
  }) {
    return DapAn(
      maDapAn: maDapAn ?? this.maDapAn,
      kyHieu: kyHieu ?? this.kyHieu,
      noiDung: noiDung ?? this.noiDung,
      laDapAnDung: laDapAnDung ?? this.laDapAnDung,
    );
  }

  factory DapAn.fromJson(Map<String, dynamic> json) {
    final rawDung = json['laDapAnDung'] ?? json['LaDapAnDung'];
    return DapAn(
      maDapAn: (json['maDapAn'] ?? json['MaDapAn'] ?? '').toString(),
      kyHieu: (json['kyHieu'] ?? 'A').toString(),
      noiDung: (json['noiDung'] ?? json['NoiDungDapAn'] ?? '').toString(),
      laDapAnDung: rawDung == true || rawDung == 1,
    );
  }
}