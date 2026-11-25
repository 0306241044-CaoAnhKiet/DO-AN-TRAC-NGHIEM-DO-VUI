import 'package:flutter/material.dart';

class ManHinhChatUser extends StatefulWidget {
  const ManHinhChatUser({super.key});

  @override
  State<ManHinhChatUser> createState() => _ManHinhChatUserState();
}

class _ManHinhChatUserState extends State<ManHinhChatUser> {
  int _tabDangChon = 0;

  final List<String> _cacTab = const [
    'Tất cả',
    'Chưa đọc (2)',
    'Khiếu nại',
    'Đã xong',
  ];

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
                overflow: TextOverflow.ellipsis,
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
            onPressed: () {},
            icon: const Icon(Icons.search, color: Color(0xFF10243A)),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.edit_square, color: Color(0xFF10243A)),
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
              child: const Row(
                children: [
                  Icon(Icons.search, color: Color(0xFF6B7280), size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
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
                  Icon(Icons.tune, color: Color(0xFF6B7280), size: 20),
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
                  onTap: () => setState(() => _tabDangChon = index),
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
            child: ListView(
              children: [
                _dongChat(
                  ten: 'Nguyễn Văn A',
                  tinNhan: '✋ Dạ nhờ Admin kiểm tra giúp em câu 1',
                  thoiGian: 'Vừa xong',
                  chuaDoc: true,
                  thoiGianXanh: true,
                ),
                _dongChat(
                  ten: 'Trần Thị Bích',
                  tinNhan: '🔵 Admin ơi cho em hỏi cách gia hạn gói',
                  thoiGian: '5 phút',
                  chuaDoc: true,
                ),
                _dongChat(
                  ten: 'Lê Minh Quân',
                  tinNhan: 'Em vừa hoàn thành trận Khoa Học Tự Nhiên...',
                  thoiGian: '12 phút',
                ),
                _dongChat(
                  ten: 'Phạm Thu Hà',
                  tinNhan: 'Cảm ơn admin đã hỗ trợ em kiểm tra,',
                  thoiGian: '30 phút',
                  daXem: true,
                ),
              ],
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
    bool chuaDoc = false,
    bool thoiGianXanh = false,
    bool daXem = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: const CircleAvatar(
        radius: 24,
        backgroundColor: Color(0xFFE0ECFF),
        child: Icon(Icons.person, color: Color(0xFF0A58CA), size: 26),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              fontWeight: thoiGianXanh ? FontWeight.w600 : FontWeight.normal,
              color: thoiGianXanh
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
              )
            else if (daXem)
              const Icon(Icons.done_all, size: 16, color: Color(0xFF0A58CA)),
          ],
        ),
      ),
    );
  }
}