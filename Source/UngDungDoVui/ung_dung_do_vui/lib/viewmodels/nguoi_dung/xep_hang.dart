import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:ung_dung_do_vui/config/api_config.dart';
import 'package:ung_dung_do_vui/models/chu_de.dart';
import 'package:ung_dung_do_vui/models/xep_hang.dart';

class BangXepHangViewModel {
  static String get baseUrl => '${ApiConfig.baseUrl}/xep-hang';

  int? maNguoiDungHienTai;
  int tabDangChon = 0;
  bool dangTai = false;
  String? thongBaoLoi;

  List<ChuDeModel> _dsChuDe = [];
  List<XepHangModel> _tatCaNguoiChoi = [];

  IO.Socket? _socket;
  bool _dangTaiLaiSocket = false;

  VoidCallback? onSocketUpdate;

  List<String> get danhMuc => _dsChuDe.map((e) => e.tenChuDe).toList();

  List<XepHangModel> get top3 => _tatCaNguoiChoi.take(3).toList();

  List<XepHangModel> get danhSachXepHang => _tatCaNguoiChoi;

  Future<dynamic> _getJson(String url) async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes));
    }

    throw Exception('Lỗi máy chủ: ${response.statusCode}');
  }

  Future<void> khoiTao({int? maNguoiDung}) async {
    if (maNguoiDung != null) {
      maNguoiDungHienTai = maNguoiDung;
    }

    dangTai = true;
    thongBaoLoi = null;

    try {
      await taiDanhMuc();

      if (_dsChuDe.isNotEmpty) {
        await taiBangXepHang();
      }
    } catch (e) {
      debugPrint('Lỗi khoiTao BXH: $e');
      thongBaoLoi = 'Không thể kết nối đến SQL Server qua API.';
    } finally {
      dangTai = false;
    }
  }

  Future<void> taiDanhMuc() async {
    debugPrint('BASE URL: $baseUrl');
debugPrint('DANH MUC URL: $baseUrl/danh-muc');
    final body = await _getJson('$baseUrl/danh-muc');

    if (body is Map && body['success'] == true && body['data'] is List) {
      final rawList = body['data'] as List;

      _dsChuDe = rawList
          .map((e) => ChuDeModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      _dsChuDe = [];
    }
  }

  Future<void> taiBangXepHang({bool hienThiLoading = true}) async {
    if (_dsChuDe.isEmpty || tabDangChon >= _dsChuDe.length) {
      _tatCaNguoiChoi = [];
      return;
    }

    if (hienThiLoading) {
      dangTai = true;
    }

    thongBaoLoi = null;

    try {
      final maChuDe = _dsChuDe[tabDangChon].maChuDe;
      final body = await _getJson('$baseUrl?maChuDe=$maChuDe');

      if (body is Map && body['success'] == true && body['data'] is List) {
        final rawList = body['data'] as List;

        _tatCaNguoiChoi = List.generate(rawList.length, (index) {
          final item = Map<String, dynamic>.from(rawList[index]);
          item['hang'] = index + 1;
          return XepHangModel.fromJson(item);
        });
      } else {
        _tatCaNguoiChoi = [];
      }
    } catch (e) {
      debugPrint('Lỗi taiBangXepHang: $e');
      thongBaoLoi = 'Không tải được dữ liệu xếp hạng từ cơ sở dữ liệu.';
    } finally {
      if (hienThiLoading) {
        dangTai = false;
      }
    }
  }

  Future<void> chonTab(int index) async {
    if (tabDangChon == index) return;

    tabDangChon = index;
    await taiBangXepHang();
  }

  // Kết nối Socket.IO
  void ketNoiSocket() {
    if (_socket != null) return;

    try {
      final apiUri = Uri.parse(ApiConfig.baseUrl);

      final socketUrl = Uri(
        scheme: apiUri.scheme,
        host: apiUri.host,
        port: apiUri.hasPort ? apiUri.port : null,
      ).toString();

      _socket = IO.io(
        socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .enableReconnection()
            .enableForceNew()
            .build(),
      );

      _socket!.onConnect((_) {
        debugPrint('Đã kết nối Socket.IO: ${_socket!.id}');
      });

      _socket!.onConnectError((error) {
        debugPrint('Lỗi kết nối Socket.IO: $error');
      });

      _socket!.onDisconnect((_) {
        debugPrint('Đã ngắt kết nối Socket.IO');
      });

      _socket!.on('leaderboard_updated', (data) {
        _xuLyCapNhatXepHang(data);
      });

      _socket!.connect();
    } catch (e) {
      debugPrint('Không thể khởi tạo Socket.IO: $e');
    }
  }

  // Tự tải lại khi chủ đề đang xem có thay đổi.
  Future<void> _xuLyCapNhatXepHang(dynamic data) async {
    if (_dangTaiLaiSocket || _dsChuDe.isEmpty) return;

    try {
      if (data is! Map) return;

      final maChuDeCapNhat = int.tryParse(data['maChuDe']?.toString() ?? '');

      if (maChuDeCapNhat == null) return;

      final maChuDeDangXem = _dsChuDe[tabDangChon].maChuDe;

      if (maChuDeCapNhat != maChuDeDangXem) return;

      _dangTaiLaiSocket = true;

      debugPrint('Bảng xếp hạng chủ đề $maChuDeDangXem có thay đổi.');

      await taiBangXepHang(hienThiLoading: false);

      onSocketUpdate?.call();
    } catch (e) {
      debugPrint('Lỗi cập nhật bảng xếp hạng qua Socket.IO: $e');
    } finally {
      _dangTaiLaiSocket = false;
    }
  }

  // Ngắt kết nối khi rời màn hình.
  void ngatKetNoiSocket() {
    _socket?.off('leaderboard_updated');
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
