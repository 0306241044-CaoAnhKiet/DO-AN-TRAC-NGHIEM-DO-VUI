import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ung_dung_do_vui/config/api_config.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

// ======================================================
// MÀN HÌNH USER CHAT VỚI ADMIN
// ======================================================

class ManHinhChatUser extends StatefulWidget {
  final int maNguoiDung;

  const ManHinhChatUser({super.key, required this.maNguoiDung});

  @override
  State<ManHinhChatUser> createState() => _ManHinhChatUserState();
}

class _ManHinhChatUserState extends State<ManHinhChatUser> {
  static const Color xanhChinh = Color(0xFF0A66C2);

  final TextEditingController _noiDungController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> danhSachTinNhan = [];

  IO.Socket? _socket;

  bool dangTai = false;
  bool dangGui = false;

  String get apiUrl =>
      '${ApiConfig.baseUrl}/chat/nguoi-dung/${widget.maNguoiDung}';

  @override
  void initState() {
    super.initState();

    _taiTinNhan();
    _ketNoiSocket();
  }

  void _ketNoiSocket() {
    _socket = IO.io(
      ApiConfig.baseUrl.replaceFirst('/api', ''),
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      debugPrint('User kết nối Socket.IO');

      _socket!.emit('tham_gia_chat', {'maNguoiDung': widget.maNguoiDung});
    });

    _socket!.on('tin_nhan_moi', (data) {
      if (!mounted || data is! Map) return;

      final maNguoiGui =
          int.tryParse(data['MaNguoiGui']?.toString() ?? '') ?? 0;

      // Chỉ tải lại khi tin nhắn đến từ Admin
      if (maNguoiGui != widget.maNguoiDung) {
        _taiTinNhan();
      }
    });

    _socket!.onConnectError((error) {
      debugPrint('Lỗi Socket.IO User: $error');
    });
  }

  @override
  void dispose() {
    _socket?.dispose();
    _noiDungController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _taiTinNhan() async {
    if (dangTai) return;

    dangTai = true;

    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(utf8.decode(response.bodyBytes));

        if (jsonData['success'] == true) {
          final List data = jsonData['data'] ?? [];

          final tinNhanMoi = data
              .map((e) => Map<String, dynamic>.from(e))
              .toList();

          if (!mounted) return;

          final coThayDoi =
              jsonEncode(danhSachTinNhan) != jsonEncode(tinNhanMoi);

          if (coThayDoi) {
            setState(() {
              danhSachTinNhan = tinNhanMoi;
            });

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
              }
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Lỗi tải tin nhắn: $e');
    } finally {
      dangTai = false;
    }
  }

  Future<void> _guiTinNhan() async {
    final noiDung = _noiDungController.text.trim();

    if (noiDung.isEmpty || dangGui) return;

    setState(() {
      dangGui = true;
    });

    try {
      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({'noiDung': noiDung}),
          )
          .timeout(const Duration(seconds: 10));

      final jsonData = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonData['success'] == true) {
        _noiDungController.clear();
        await _taiTinNhan();
      } else {
        throw Exception(jsonData['message'] ?? 'Gửi tin nhắn thất bại');
      }
    } catch (e) {
      debugPrint('Lỗi gửi tin nhắn: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      if (mounted) {
        setState(() {
          dangGui = false;
        });
      }
    }
  }

  String _dinhDangGio(dynamic thoiGian) {
    if (thoiGian == null) return '';

    try {
      final time = DateTime.parse(thoiGian.toString()).toLocal();

      return '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  Widget _itemTinNhan(Map<String, dynamic> tinNhan) {
    final int maNguoiGui = int.tryParse(tinNhan['MaNguoiGui'].toString()) ?? 0;

    final bool laTinCuaUser = maNguoiGui == widget.maNguoiDung;

    final gio = _dinhDangGio(tinNhan['ThoiGianGui']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: laTinCuaUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!laTinCuaUser) ...[
            const CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFDCE9FF),
              child: Icon(Icons.support_agent, size: 16, color: xanhChinh),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: laTinCuaUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: laTinCuaUser ? xanhChinh : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    tinNhan['NoiDung']?.toString() ?? '',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: laTinCuaUser
                          ? Colors.white
                          : const Color(0xFF1F2937),
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      gio,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    if (laTinCuaUser) ...[
                      const SizedBox(width: 4),
                      Icon(
                        tinNhan['DaDoc'] == true || tinNhan['DaDoc'] == 1
                            ? Icons.done_all
                            : Icons.done,
                        size: 15,
                        color: xanhChinh,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (laTinCuaUser) const SizedBox(width: 28),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF10243A)),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xFFDCE9FF),
              child: Icon(Icons.support_agent, color: xanhChinh, size: 22),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Hỗ trợ EduQuest',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10243A),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.verified, color: Color(0xFF1D6CE0), size: 16),
                    ],
                  ),
                  Text(
                    '• Hỗ trợ trực tuyến',
                    style: TextStyle(fontSize: 11, color: Color(0xFF16A34A)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: danhSachTinNhan.isEmpty
                ? const Center(
                    child: Text(
                      'Chưa có tin nhắn.\n'
                      'Hãy gửi lời nhắn cho Admin nhé!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    itemCount: danhSachTinNhan.length,
                    itemBuilder: (context, index) {
                      return _itemTinNhan(danhSachTinNhan[index]);
                    },
                  ),
          ),
          _khungNhapTinNhan(),
        ],
      ),
    );
  }

  Widget _khungNhapTinNhan() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F6),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _noiDungController,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Nhắn tin...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _nutGui(),
          ],
        ),
      ),
    );
  }

  Widget _nutGui() {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: xanhChinh, shape: BoxShape.circle),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: dangGui ? null : _guiTinNhan,
        icon: dangGui
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.send, color: Colors.white, size: 19),
      ),
    );
  }
}

// ======================================================
// MÀN HÌNH ADMIN CHAT VỚI TỪNG USER
// ======================================================

class ManHinhChatVoiUser extends StatefulWidget {
  final int maNguoiDung;
  final int maAdmin;
  final String tenNguoiDung;

  const ManHinhChatVoiUser({
    super.key,
    required this.maNguoiDung,
    required this.maAdmin,
    required this.tenNguoiDung,
  });

  @override
  State<ManHinhChatVoiUser> createState() => _ManHinhChatVoiUserState();
}

class _ManHinhChatVoiUserState extends State<ManHinhChatVoiUser> {
  static const Color xanhChinh = Color(0xFF0A66C2);

  final TextEditingController _noiDungController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> danhSachTinNhan = [];

  IO.Socket? _socket;

  bool dangTai = true;
  bool _dangTaiTinNhan = false;
  bool dangGui = false;

  String get apiUrl =>
      '${ApiConfig.baseUrl}/chat/admin/nguoi-dung/${widget.maNguoiDung}';

  @override
  void initState() {
    super.initState();

    _taiTinNhan();
    _ketNoiSocket();
  }

  void _ketNoiSocket() {
    _socket = IO.io(
      ApiConfig.baseUrl.replaceFirst('/api', ''),
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      debugPrint('Admin kết nối Socket.IO');

      _socket!.emit('tham_gia_chat', {'maNguoiDung': widget.maAdmin});
    });

    _socket!.on('tin_nhan_moi', (data) {
      if (!mounted || data is! Map) return;

      final maNguoiGui =
          int.tryParse(data['MaNguoiGui']?.toString() ?? '') ?? 0;

      // Tải lại khi User hoặc Admin khác gửi tin nhắn
      if (maNguoiGui != widget.maAdmin) {
        _taiTinNhan();
      }
    });

    _socket!.onConnectError((error) {
      debugPrint('Lỗi Socket.IO Admin: $error');
    });
  }

  @override
  void dispose() {
    _socket?.dispose();
    _noiDungController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ADMIN LẤY TIN NHẮN CỦA USER
  Future<void> _taiTinNhan() async {
    if (_dangTaiTinNhan) return;

    _dangTaiTinNhan = true;

    try {
      final uri = Uri.parse(
        apiUrl,
      ).replace(queryParameters: {'maAdmin': widget.maAdmin.toString()});

      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      final jsonData = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonData['success'] == true) {
        final List data = jsonData['data'] ?? [];

        final tinNhanMoi = data
            .map((e) => Map<String, dynamic>.from(e))
            .toList();

        if (!mounted) return;

        final coThayDoi = jsonEncode(danhSachTinNhan) != jsonEncode(tinNhanMoi);

        setState(() {
          danhSachTinNhan = tinNhanMoi;
          dangTai = false;
        });

        if (coThayDoi) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
        }
      } else {
        throw Exception(jsonData['message'] ?? 'Không thể tải tin nhắn');
      }
    } catch (e) {
      debugPrint('Lỗi Admin tải tin nhắn: $e');

      if (mounted) {
        setState(() {
          dangTai = false;
        });
      }
    } finally {
      _dangTaiTinNhan = false;
    }
  }

  // ADMIN GỬI TIN NHẮN CHO USER
  Future<void> _guiTinNhan() async {
    final noiDung = _noiDungController.text.trim();

    if (noiDung.isEmpty || dangGui) return;

    setState(() {
      dangGui = true;
    });

    try {
      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({'maAdmin': widget.maAdmin, 'noiDung': noiDung}),
          )
          .timeout(const Duration(seconds: 10));

      final jsonData = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonData['success'] == true) {
        _noiDungController.clear();
        await _taiTinNhan();
      } else {
        throw Exception(jsonData['message'] ?? 'Gửi tin nhắn thất bại');
      }
    } catch (e) {
      debugPrint('Lỗi Admin gửi tin nhắn: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi gửi tin nhắn: $e'),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          dangGui = false;
        });
      }
    }
  }

  String _dinhDangGio(dynamic thoiGian) {
    if (thoiGian == null) return '';

    try {
      final time = DateTime.parse(thoiGian.toString()).toLocal();

      return '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  // HIỂN THỊ TIN NHẮN
  Widget _itemTinNhan(Map<String, dynamic> tinNhan) {
    final int maNguoiGui = int.tryParse(tinNhan['MaNguoiGui'].toString()) ?? 0;

    // Tin nhắn của Admin nằm bên phải
    // Tin nhắn của User nằm bên trái
    final bool laTinCuaAdmin = maNguoiGui == widget.maAdmin;

    final gio = _dinhDangGio(tinNhan['ThoiGianGui']);

    final daDoc = tinNhan['DaDoc'] == true || tinNhan['DaDoc'] == 1;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: laTinCuaAdmin
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!laTinCuaAdmin) ...[
            const CircleAvatar(
              radius: 14,
              backgroundColor: Color(0xFFDCE9FF),
              child: Icon(Icons.person, size: 16, color: xanhChinh),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: laTinCuaAdmin
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: laTinCuaAdmin ? xanhChinh : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    tinNhan['NoiDung']?.toString() ?? '',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: laTinCuaAdmin
                          ? Colors.white
                          : const Color(0xFF1F2937),
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      gio,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    if (laTinCuaAdmin) ...[
                      const SizedBox(width: 4),
                      Icon(
                        daDoc ? Icons.done_all : Icons.done,
                        size: 15,
                        color: xanhChinh,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (laTinCuaAdmin) const SizedBox(width: 28),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF10243A)),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 19,
              backgroundColor: Color(0xFFDCE9FF),
              child: Icon(Icons.person, color: xanhChinh, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tenNguoiDung,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10243A),
                    ),
                  ),
                  const Text(
                    'Người dùng',
                    style: TextStyle(fontSize: 11, color: Color(0xFF16A34A)),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _taiTinNhan,
            icon: const Icon(Icons.refresh, color: Color(0xFF10243A)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: dangTai && danhSachTinNhan.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : danhSachTinNhan.isEmpty
                ? const Center(
                    child: Text(
                      'Chưa có tin nhắn nào',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    itemCount: danhSachTinNhan.length,
                    itemBuilder: (context, index) {
                      return _itemTinNhan(danhSachTinNhan[index]);
                    },
                  ),
          ),
          _khungNhapTinNhan(),
        ],
      ),
    );
  }

  Widget _khungNhapTinNhan() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F6),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _noiDungController,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Nhắn tin cho người dùng...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF9CA3AF),
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: xanhChinh,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: dangGui ? null : _guiTinNhan,
                icon: dangGui
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send, color: Colors.white, size: 19),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
