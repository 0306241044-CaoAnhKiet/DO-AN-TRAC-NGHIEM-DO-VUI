class DapAn {
  // Phiên bản 1
  final int maDapAnInt;
  final String noiDungDapAn;

  // Phiên bản 2
  final String maDapAn;
  final String kyHieu;
  final String noiDung;

  final bool laDapAnDung;

  DapAn({
    String? maDapAn,
    int? maDapAnInt,
    String? noiDung,
    String? noiDungDapAn,
    this.kyHieu = 'A',
    this.laDapAnDung = false,
  }) : maDapAn = maDapAn ?? (maDapAnInt?.toString() ?? ''),
       maDapAnInt = maDapAnInt ?? int.tryParse(maDapAn ?? '') ?? 0,
       noiDung = noiDung ?? noiDungDapAn ?? '',
       noiDungDapAn = noiDungDapAn ?? noiDung ?? '';

  DapAn copyWith({
    String? maDapAn,
    int? maDapAnInt,
    String? kyHieu,
    String? noiDung,
    String? noiDungDapAn,
    bool? laDapAnDung,
  }) {
    return DapAn(
      maDapAn: maDapAn ?? this.maDapAn,
      maDapAnInt: maDapAnInt ?? this.maDapAnInt,
      kyHieu: kyHieu ?? this.kyHieu,
      noiDung: noiDung ?? noiDungDapAn ?? this.noiDung,
      noiDungDapAn: noiDungDapAn ?? noiDung ?? this.noiDungDapAn,
      laDapAnDung: laDapAnDung ?? this.laDapAnDung,
    );
  }

  factory DapAn.fromJson(Map<String, dynamic> json) {
    final rawDung = json['laDapAnDung'] ?? json['LaDapAnDung'];

    final ma = (json['maDapAn'] ?? json['MaDapAn'] ?? '').toString();

    final noiDung =
        (json['noiDung'] ?? json['noiDungDapAn'] ?? json['NoiDungDapAn'] ?? '')
            .toString();

    return DapAn(
      maDapAn: ma,
      maDapAnInt: int.tryParse(ma) ?? 0,
      kyHieu: (json['kyHieu'] ?? 'A').toString(),
      noiDung: noiDung,
      noiDungDapAn: noiDung,
      laDapAnDung:
          rawDung == true ||
          rawDung == 1 ||
          rawDung.toString() == '1' ||
          rawDung.toString().toLowerCase() == 'true',
    );
  }
}
