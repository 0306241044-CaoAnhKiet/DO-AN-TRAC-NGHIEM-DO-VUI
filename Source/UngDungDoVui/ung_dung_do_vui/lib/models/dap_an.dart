class DapAn {
  final int maDapAn;
  final String noiDungDapAn;
  final bool laDapAnDung;

  DapAn({
    required this.maDapAn,
    required this.noiDungDapAn,
    required this.laDapAnDung,
  });

  factory DapAn.fromJson(Map<String, dynamic> json) {
    final value = json['laDapAnDung'];

    return DapAn(
      maDapAn: int.tryParse(json['maDapAn']?.toString() ?? '') ?? 0,
      noiDungDapAn: json['noiDungDapAn']?.toString() ?? '',
      laDapAnDung: value == true ||
          value == 1 ||
          value.toString() == '1' ||
          value.toString().toLowerCase() == 'true',
    );
  }
}