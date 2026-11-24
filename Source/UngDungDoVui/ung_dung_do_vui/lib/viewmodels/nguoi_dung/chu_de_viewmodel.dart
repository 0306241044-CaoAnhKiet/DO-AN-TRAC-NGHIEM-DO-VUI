import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';

import '../../models/chu_de.dart';

class ChuDeViewModel extends ChangeNotifier {
  ChuDeViewModel._internal();

  static final ChuDeViewModel instance = ChuDeViewModel._internal();

  static String get baseUrl => ApiConfig.baseUrl;

  List<ChuDe> danhSachChuDe = [];

  bool dangTai = false;
  String? loi;

  Future<void> taiDanhSachChuDe() async {
    if (dangTai) return;

    dangTai = true;
    loi = null;
    notifyListeners();

    try {
      final response = await http
          .get(Uri.parse('$baseUrl/api/chu-de'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Lỗi HTTP: ${response.statusCode}');
      }

      final json = jsonDecode(response.body);

      if (json['success'] != true) {
        throw Exception(json['message'] ?? 'Không thể tải chủ đề');
      }

      final List<dynamic> data = json['data'];

      danhSachChuDe = data.map((item) {
        final id = item['MaChuDe'];
        final ten = item['TenChuDe'] ?? 'Chưa có tên';

        return ChuDe(
          id: id.toString(),
          tenChuDe: ten.toString(),
          icon: _layIcon(ten.toString()),
          mauSac: _layMauSac(int.tryParse(id.toString()) ?? 0),
        );
      }).toList();

      debugPrint('ĐÃ TẢI ${danhSachChuDe.length} CHỦ ĐỀ');
    } catch (e) {
      loi = e.toString();
      debugPrint('LỖI TẢI CHỦ ĐỀ: $e');
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }

  IconData _layIcon(String ten) {
    switch (ten.toLowerCase()) {
      case 'tin học':
        return Icons.computer_rounded;
      case 'toán học':
        return Icons.calculate_rounded;
      case 'lịch sử':
        return Icons.account_balance_rounded;
      case 'địa lý':
        return Icons.public_rounded;
      case 'khoa học':
        return Icons.science_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Color _layMauSac(int id) {
    const mauSac = [
      Color(0xFF1D6CE0),
      Color(0xFF10B981),
      Color(0xFF8B5CF6),
      Color(0xFFF59E0B),
      Color(0xFF0891B2),
    ];

    return mauSac[(id > 0 ? id - 1 : 0) % mauSac.length];
  }
}
