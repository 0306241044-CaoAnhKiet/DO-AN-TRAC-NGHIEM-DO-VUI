import 'package:flutter/material.dart';
import 'dieu_huong_quan_tri.dart';

class ManHinhQuanLyTaiKhoan extends StatefulWidget {
  const ManHinhQuanLyTaiKhoan({super.key});

  @override
  State<ManHinhQuanLyTaiKhoan> createState() => _ManHinhQuanLyTaiKhoanState();
}

class _ManHinhQuanLyTaiKhoanState extends State<ManHinhQuanLyTaiKhoan> {
  int _selectedFilter = 0;

  void _hienThiPopupKhoaTaiKhoan(BuildContext context, String name, String id, String avatarText, String email, String lop) {
    int thoiHanDuocChon = 0; 

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFFFEE2E2),
                          child: const Icon(Icons.manage_accounts_outlined, color: Color(0xFFDC2626), size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Quản Lý Tài Khoản', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                              Text('Khóa và quản lý trạng thái tài khoản', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: const Color(0xFF5FA8F5).withOpacity(0.2),
                                child: Text(avatarText, style: const TextStyle(color: Color(0xFF0A49B5), fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                              Positioned(
                                right: 0, bottom: 0,
                                child: Container(
                                  width: 13, height: 13,
                                  decoration: BoxDecoration(color: const Color(0xFF16A34A), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFFD6E4FF), borderRadius: BorderRadius.circular(6)),
                                      child: Text(id, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5))),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(email, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                Text(lop, style: const TextStyle(fontSize: 12, color: Color(0xFF0A49B5))),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Thời hạn khóa áp dụng', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildTimeOption('7 Ngày', 0, thoiHanDuocChon, (val) => setStateDialog(() => thoiHanDuocChon = val))),
                        const SizedBox(width: 8),
                        Expanded(child: _buildTimeOption('30 Ngày', 1, thoiHanDuocChon, (val) => setStateDialog(() => thoiHanDuocChon = val))),
                        const SizedBox(width: 8),
                        Expanded(child: _buildTimeOption('Vĩnh viễn', 2, thoiHanDuocChon, (val) => setStateDialog(() => thoiHanDuocChon = val))),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFF1F5F9),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Hủy', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              // Logic xác nhận khóa
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDC2626),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.block, size: 18, color: Colors.white),
                            label: const Text('Xác nhận khóa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildTimeOption(String text, int index, int selectedIndex, Function(int) onSelect) {
    bool isSelected = index == selectedIndex;
    return GestureDetector(
      onTap: () => onSelect(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD6E4FF) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF0A49B5) : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  void _hienThiPopupXoaTaiKhoan(BuildContext context, String name, String id) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(color: Color(0xFFFEE2E2), shape: BoxShape.circle),
                  child: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 28),
                ),
                const SizedBox(height: 16),
                const Text('Xóa tài khoản?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.5),
                    children: [
                      const TextSpan(text: 'Xóa tài khoản của\n'),
                      TextSpan(text: '$name ($id)', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                      const TextSpan(text: '?'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Hủy', style: TextStyle(color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // Logic xác nhận xóa
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        child: const Text('Xác nhận xóa', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAdminAppBar(title: 'Tài Khoản'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Tìm theo tên, @username hoặc mã #ID...',
                hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF475569)),
                filled: true,
                fillColor: const Color(0xFFE9EEF6),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(0, 'Tất cả', count: '24', isCheck: true), const SizedBox(width: 8),
                  _buildFilterChip(1, 'Đang hoạt động', dotColor: const Color(0xFF16A34A)), const SizedBox(width: 8),
                  _buildFilterChip(2, 'Đã khóa', dotColor: const Color(0xFFDC2626)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Text('Danh sách thành viên', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFFD6E4FF), borderRadius: BorderRadius.circular(12)),
                  child: const Text('3 tài khoản', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5))),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildUserCard(
              name: 'Trần Thị Mai', id: '#ND045', username: '@mai.tran', avatarText: 'TM', email: 'mai.tran045@thpt-chuyen.edu.vn', lop: 'Khối 12 - Lớp 12A3', isOnline: true,
              rankLabel: 'Kim cương (85đ)', rankIcon: Icons.diamond_outlined, rankBg: const Color(0xFFD6E4FF), rankColor: const Color(0xFF0A49B5),
              isActive: true, points: '1,280', done: '92', correct: '78', wrong: '14',
            ),
            const SizedBox(height: 14),
            _buildUserCard(
              name: 'Lê Hoàng Nam', id: '#ND011', username: '@nam.le', avatarText: 'LN', email: 'nam.le@thpt.edu.vn', lop: 'Khối 11 - Lớp 11B', isOnline: false,
              rankLabel: 'Hạng Bạc (35đ)', rankIcon: Icons.shield_outlined, rankBg: const Color(0xFFE2E8F0), rankColor: const Color(0xFF334155),
              isActive: false, points: '420', done: '40', correct: '28', wrong: '12',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(int index, String label, {String? count, Color? dotColor, bool isCheck = false}) {
    final selected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: selected ? const Color(0xFF0A49B5) : const Color(0xFFE9EEF6), borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            if (isCheck && selected) ...[const Icon(Icons.check, size: 16, color: Colors.white), const SizedBox(width: 6)],
            if (dotColor != null) ...[Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)), const SizedBox(width: 6)],
            Text(label, style: TextStyle(color: selected ? Colors.white : const Color(0xFF334155), fontWeight: FontWeight.w600, fontSize: 13)),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                child: Text(count, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard({
    required String name, required String id, required String username, required String avatarText,
    required String email, required String lop, required bool isOnline, required String rankLabel, 
    required IconData rankIcon, required Color rankBg, required Color rankColor, 
    required bool isActive, required String points, required String done, required String correct, required String wrong,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  CircleAvatar(radius: 24, backgroundColor: const Color(0xFF5FA8F5), child: Text(avatarText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                  Positioned(
                    right: 0, bottom: 0,
                    child: Container(
                      width: 13, height: 13,
                      decoration: BoxDecoration(color: isOnline ? const Color(0xFF34D399) : const Color(0xFFB91C1C), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFE9EEF6), borderRadius: BorderRadius.circular(6)),
                      child: Text(id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                    ),
                    Text(username, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: rankBg, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    Icon(rankIcon, size: 14, color: rankColor),
                    const SizedBox(width: 4),
                    Text(rankLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: rankColor)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFF4F6FA), borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Trạng thái', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: isActive ? const Color(0xFF15803D) : const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              Container(width: 6, height: 6, decoration: BoxDecoration(color: isActive ? Colors.white : const Color(0xFFDC2626), shape: BoxShape.circle)),
                              const SizedBox(width: 6),
                              Text(isActive ? 'Hoạt động' : 'Tạm khóa', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isActive ? Colors.white : const Color(0xFFB91C1C))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Điểm', style: TextStyle(fontSize: 11, color: Color(0xFF0A49B5), fontWeight: FontWeight.w600)),
                        Text(points, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5))),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 20, color: Color(0xFFE2E8F0)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMiniStat('Đã làm', done, const Color(0xFF0F172A)),
                    _buildMiniStat('Đúng', correct, const Color(0xFF15803D)),
                    _buildMiniStat('Sai', wrong, const Color(0xFFDC2626)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: isActive
                ? [
                 
                    _buildActionBtn(Icons.lock_outline, 'Khóa', const Color(0xFFFEE2E2), const Color(0xFFB91C1C), onTap: () => _hienThiPopupKhoaTaiKhoan(context, name, id, avatarText, email, lop)),
                    const SizedBox(width: 8),
                    _buildActionBtn(Icons.close_rounded, 'Xóa', const Color(0xFFDC2626), Colors.white, onTap: () => _hienThiPopupXoaTaiKhoan(context, name, id)),
                  ]
                : [
                   
                    _buildActionBtn(Icons.lock_open_outlined, 'Mở khóa', const Color(0xFFF1F5F9), const Color(0xFF334155), onTap: () {}),
                    const SizedBox(width: 8),
                    _buildActionBtn(Icons.close_rounded, 'Xóa', const Color(0xFFDC2626), Colors.white, onTap: () => _hienThiPopupXoaTaiKhoan(context, name, id)),
                  ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildActionBtn(IconData icon, String label, Color bg, Color fg, {bool border = false, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg, 
          borderRadius: BorderRadius.circular(10),
          border: border ? Border.all(color: const Color(0xFFE2E8F0)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
          ],
        ),
      ),
    );
  }
}