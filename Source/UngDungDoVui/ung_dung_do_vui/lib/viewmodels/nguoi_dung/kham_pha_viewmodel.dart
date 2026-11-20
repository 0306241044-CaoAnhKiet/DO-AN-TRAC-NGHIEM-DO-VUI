import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

class MucChuDeKhamPha {
  final String id;
  final String tenChuDe;
  final int soCauHoi;

  const MucChuDeKhamPha({
    required this.id,
    required this.tenChuDe,
    required this.soCauHoi,
  });

  factory MucChuDeKhamPha.fromJson(Map<String, dynamic> json) {
    return MucChuDeKhamPha(
      id: (json['id'] ?? json['maChuDe'] ?? '').toString(),
      tenChuDe: (json['tenChuDe'] ?? '').toString(),
      soCauHoi: int.tryParse((json['soCauHoi'] ?? 0).toString()) ?? 0,
    );
  }
}

class KhamPhaViewModel extends ChangeNotifier {
  static final KhamPhaViewModel instance = KhamPhaViewModel._();

  KhamPhaViewModel._() {
    taiDanhSachChuDe();
  }

  List<MucChuDeKhamPha> _tatCaChuDe = [];
  String _tuKhoa = '';
  String _boLocDangChon = 'Tất cả';
  bool _dangTai = false;
  String? _loiKetNoi;

  bool get dangTai => _dangTai;
  String? get loiKetNoi => _loiKetNoi;
  String get boLocDangChon => _boLocDangChon;

  List<String> get danhSachBoLoc {
    return ['Tất cả', ..._tatCaChuDe.map((e) => e.tenChuDe)];
  }

  List<MucChuDeKhamPha> get danhSachHienThi {
    return _tatCaChuDe.where((chuDe) {
      final khopBoLoc = _boLocDangChon == 'Tất cả' ||
          chuDe.tenChuDe.toLowerCase() == _boLocDangChon.toLowerCase();
      final q = _tuKhoa.trim().toLowerCase();
      final khopTimKiem = q.isEmpty ||
          chuDe.tenChuDe.toLowerCase().contains(q) ||
          chuDe.id.toLowerCase().contains(q);
      return khopBoLoc && khopTimKiem;
    }).toList();
  }

  void capNhatTimKiem(String giaTri) {
    _tuKhoa = giaTri;
    notifyListeners();
  }

  void chonBoLoc(String boLoc) {
    _boLocDangChon = boLoc;
    notifyListeners();
  }

  Future<void> taiDanhSachChuDe() async {
    _dangTai = true;
    _loiKetNoi = null;
    notifyListeners();

    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/chu-de');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> data = body['data'] ?? [];
        _tatCaChuDe = data
            .map((item) => MucChuDeKhamPha.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        _loiKetNoi = 'Lỗi máy chủ (${response.statusCode})';
      }
    } catch (e) {
      _loiKetNoi = 'Không thể kết nối Backend ($e)';
    } finally {
      _dangTai = false;
      notifyListeners();
    }
  }
}