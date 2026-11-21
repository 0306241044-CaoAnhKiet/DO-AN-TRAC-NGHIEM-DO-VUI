import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cap_bac.dart';
import '../models/nguoi_dung.dart';

class CapBacRepository {
  // Android Emulator: http://10.0.2.2:3000
  // Windows/Desktop: http://localhost:3000
  static const String baseUrl = 'http://localhost:3000';
  static const Duration timeout = Duration(seconds: 30);

  Map<String, dynamic> _parse(http.Response response) {
    final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Dữ liệu Backend trả về không hợp lệ.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300 || decoded['success'] != true) {
      throw Exception(decoded['message'] ?? 'Yêu cầu API thất bại (${response.statusCode}).');
    }
    return decoded;
  }

  Future<List<CapBac>> layDanhSachCapBac() async {
    final response = await http.get(Uri.parse('$baseUrl/api/cap-bac')).timeout(timeout);
    final data = _parse(response)['data'] as List<dynamic>;
    return data.map((e) => CapBac.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<CapBac> themCapBac(String ten, int diem, String iconKey) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/cap-bac'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'TenCapBac': ten, 'DiemYeuCau': diem, 'IconKey': iconKey}),
    ).timeout(timeout);
    return CapBac.fromJson(Map<String, dynamic>.from(_parse(response)['data']));
  }

  Future<CapBac> suaCapBac(int id, String ten, int diem, String iconKey) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/cap-bac/$id'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'TenCapBac': ten, 'DiemYeuCau': diem, 'IconKey': iconKey}),
    ).timeout(timeout);
    return CapBac.fromJson(Map<String, dynamic>.from(_parse(response)['data']));
  }

  Future<void> xoaCapBac(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/api/cap-bac/$id')).timeout(timeout);
    _parse(response);
  }

  Future<List<NguoiDung>> layDanhSachNguoiDung() async {
    final response = await http.get(Uri.parse('$baseUrl/api/cap-bac/nguoi-dung')).timeout(timeout);
    final data = _parse(response)['data'] as List<dynamic>;
    return data.map((e) => NguoiDung.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<void> capNhatDiem(int maNguoiDung, int diemSo) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/cap-bac/nguoi-dung/$maNguoiDung/diem'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'DiemSo': diemSo}),
    ).timeout(timeout);
    _parse(response);
  }

  Future<int> resetMuaMoi() async {
    final response = await http.post(Uri.parse('$baseUrl/api/cap-bac/reset-mua-moi')).timeout(timeout);
    final data = _parse(response)['data'] as Map<String, dynamic>;
    return (data['soNguoiDungDaReset'] as num).toInt();
  }
}
