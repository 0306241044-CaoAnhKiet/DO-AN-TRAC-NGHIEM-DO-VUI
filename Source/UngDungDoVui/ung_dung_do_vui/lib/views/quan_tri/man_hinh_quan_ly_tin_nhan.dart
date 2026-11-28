import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import 'man_hinh_chat_user.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ManHinhQuanLyTinNhan extends StatefulWidget {
  final int maAdmin;

  const ManHinhQuanLyTinNhan({super.key, required this.maAdmin});

  @override
  State<ManHinhQuanLyTinNhan> createState() => _ManHinhQuanLyTinNhanState();
}

class _ManHinhQuanLyTinNhanState extends State<ManHinhQuanLyTinNhan> {
  int _tabDangChon = 0;

  final TextEditingController _timKiemController = TextEditingController();

  List<dynamic> _danhSachChat = [];
  bool _dangTai = true;
  String? _loi;

  IO.Socket? _socket;

  String get apiUrl => '${ApiConfig.baseUrl}/chat/admin';

  final List<String> _cacTab = ['Tất cả', 'Chưa đọc (0)'];

  @override
  void initState() {
    super.initState();

    _layDanhSachChat();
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
      debugPrint('Admin đã kết nối Socket.IO');

      _socket!.emit('tham_gia_chat', {'maNguoiDung': widget.maAdmin});
    });

    _socket!.on('tin_nhan_moi', (data) {
      debugPrint('Admin nhận tin nhắn mới: $data');
      _layDanhSachChat();
    });

    _socket!.onDisconnect((_) {
      debugPrint('Admin đã ngắt kết nối Socket.IO');
    });

    _socket!.onConnectError((error) {
      debugPrint('Lỗi kết nối Socket.IO: $error');
    });
  }

  @override
  void dispose() {
    _socket?.dispose();
    _timKiemController.dispose();
    super.dispose();
  }

  Future<void> _layDanhSachChat() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(utf8.decode(response.bodyBytes));

        if (jsonData['success'] == true) {
          if (!mounted) return;

          setState(() {
            _danhSachChat = jsonData['data'] ?? [];
            _dangTai = false;
            _loi = null;

            final soTinChuaDoc = _danhSachChat.fold<int>(
              0,
              (tong, chat) =>
                  tong + ((chat['SoTinChuaDoc'] as num?)?.toInt() ?? 0),
            );

            _cacTab[1] = 'Chưa đọc ($soTinChuaDoc)';
          });
        }
      } else {
        throw Exception('Lỗi Server: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _dangTai = false;
        _loi = 'Không thể tải danh sách tin nhắn';
      });

      debugPrint('Lỗi lấy danh sách chat: $e');
    }
  }

  String _dinhDangThoiGian(dynamic thoiGian) {
    if (thoiGian == null) return '';

    final ngayGui = DateTime.tryParse(thoiGian.toString());

    if (ngayGui == null) return '';

    final khoangCach = DateTime.now().difference(ngayGui);

    if (khoangCach.inSeconds < 60) {
      return 'Vừa xong';
    } else if (khoangCach.inMinutes < 60) {
      return '${khoangCach.inMinutes} phút';
    } else if (khoangCach.inHours < 24) {
      return '${khoangCach.inHours} giờ';
    } else {
      return '${ngayGui.day}/${ngayGui.month}';
    }
  }

  List<dynamic> get _danhSachHienThi {
    final tuKhoa = _timKiemController.text.trim().toLowerCase();

    return _danhSachChat.where((chat) {
      final ten = (chat['TenHienThi'] ?? '').toString().toLowerCase();

      final noiDung = (chat['TinNhanCuoi'] ?? '').toString().toLowerCase();

      final dungTimKiem = ten.contains(tuKhoa) || noiDung.contains(tuKhoa);

      final soTinChuaDoc = (chat['SoTinChuaDoc'] as num?)?.toInt() ?? 0;

      final dungTab = _tabDangChon == 0 || soTinChuaDoc > 0;

      return dungTimKiem && dungTab;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF10243A)),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: Color(0xFFE0ECFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                color: Color(0xFF0A58CA),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Đoạn chat',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF10243A),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _layDanhSachChat,
            icon: const Icon(Icons.refresh, color: Color(0xFF10243A)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Color(0xFF6B7280), size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _timKiemController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Tìm kiếm cuộc trò chuyện...',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9CA3AF),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _cacTab.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final dangChon = _tabDangChon == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _tabDangChon = index;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dangChon
                          ? const Color(0xFF0A58CA)
                          : const Color(0xFFF1F3F6),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      _cacTab[index],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: dangChon
                            ? Colors.white
                            : const Color(0xFF4B5563),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _dangTai
                ? const Center(child: CircularProgressIndicator())
                : _loi != null && _danhSachChat.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_loi!),
                        TextButton(
                          onPressed: _layDanhSachChat,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  )
                : _danhSachHienThi.isEmpty
                ? const Center(
                    child: Text(
                      'Chưa có tin nhắn nào',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _layDanhSachChat,
                    child: ListView.builder(
                      itemCount: _danhSachHienThi.length,
                      itemBuilder: (context, index) {
                        final chat = _danhSachHienThi[index];

                        final soTinChuaDoc =
                            (chat['SoTinChuaDoc'] as num?)?.toInt() ?? 0;

                        final ten =
                            chat['TenHienThi']?.toString() ?? 'Người dùng';

                        final tinNhan =
                            chat['TinNhanCuoi']?.toString() ??
                            'Chưa có tin nhắn';

                        return _dongChat(
                          ten: ten,
                          tinNhan: tinNhan,
                          thoiGian: _dinhDangThoiGian(chat['ThoiGianGui']),
                          chuaDoc: soTinChuaDoc > 0,
                          maNguoiDung: chat['MaNguoiDung'],
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _dongChat({
    required String ten,
    required String tinNhan,
    required String thoiGian,
    required bool chuaDoc,
    required dynamic maNguoiDung,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: const CircleAvatar(
        radius: 24,
        backgroundColor: Color(0xFFE0ECFF),
        child: Icon(Icons.person, color: Color(0xFF0A58CA), size: 26),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              ten,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF10243A),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            thoiGian,
            style: TextStyle(
              fontSize: 12,
              fontWeight: chuaDoc ? FontWeight.w600 : FontWeight.normal,
              color: chuaDoc
                  ? const Color(0xFF0A58CA)
                  : const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                tinNhan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: chuaDoc ? FontWeight.w600 : FontWeight.normal,
                  color: chuaDoc
                      ? const Color(0xFF1F2937)
                      : const Color(0xFF6B7280),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (chuaDoc)
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Color(0xFF0A58CA),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
      onTap: () {
        final int? idUser = int.tryParse(maNguoiDung.toString());

        if (idUser == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không tìm thấy mã người dùng')),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ManHinhChatVoiUser(
              maNguoiDung: idUser,
              maAdmin: widget.maAdmin,
              tenNguoiDung: ten,
            ),
          ),
        ).then((_) {
          _layDanhSachChat();
        });
      },
    );
  }
}
