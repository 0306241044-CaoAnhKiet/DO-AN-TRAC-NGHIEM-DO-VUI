import 'package:flutter/material.dart';
import 'dieu_huong_quan_tri.dart';

class ManHinhTongQuan extends StatelessWidget {
  const ManHinhTongQuan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAdminAppBar(title: 'Trang Chủ', showLogo: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Xin chào
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0A49B5), Color(0xFF1D6CE0)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            const Text('HỆ THỐNG TRỰC TUYẾN 99.9%', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text('Xin chào, Quản trị viên!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('Thứ Năm, 12 Tháng 11 • 08:03', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.verified_user_outlined, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Header Tổng quan hệ thống
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng quan hệ thống', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                Row(
                  children: const [
                    Text('Theo thời gian thực', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0A49B5))),
                    SizedBox(width: 4),
                    Icon(Icons.refresh, size: 15, color: Color(0xFF0A49B5)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2 thẻ thống kê nhỏ
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.people_outline, value: '1,420', label: 'Tổng số tài khoản',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFE0EAFF), borderRadius: BorderRadius.circular(12)),
                      child: const Text('+12%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0A49B5))),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.category_outlined, value: '18', label: 'Chủ đề kích hoạt',
                    trailing: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF16A34A), shape: BoxShape.circle)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildStatCard(
              icon: Icons.quiz_outlined, value: '4,850', label: 'Câu hỏi trắc nghiệm',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(12)),
                child: const Text('Đã duyệt', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
              ),
            ),
            const SizedBox(height: 12),

            // Lượt thi trực tuyến hôm nay
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: const Color(0xFFEBF2FF), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.show_chart, color: Color(0xFF0A49B5), size: 18),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Lượt thi trực tuyến hôm nay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                      const Text('100 / 150 chỉ tiêu', style: TextStyle(color: Color(0xFF0A49B5), fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('98 bài nộp', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('Tăng 34% so với khung giờ sáng hôm qua', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        ],
                      ),
                      const Icon(Icons.trending_up, color: Color(0xFF0A49B5), size: 36),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: const LinearProgressIndicator(value: 98 / 150, minHeight: 6, backgroundColor: Color(0xFFE2E8F0), color: Color(0xFF0A49B5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Thao tác nhanh
            const Text('Thao tác nhanh', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFF0A49B5), borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.add_box_outlined, color: Colors.white, size: 22),
                        ),
                        const SizedBox(height: 14),
                        const Text('Thêm câu hỏi mới', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        const Text('Soạn trắc nghiệm nhanh', style: TextStyle(color: Colors.white70, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.manage_accounts_outlined, color: Color(0xFF334155), size: 22),
                        ),
                        const SizedBox(height: 14),
                        const Text('Quản lý tài khoản', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14)),
                        const Text('Học sinh', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Hoạt động gần đây
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.history, size: 20, color: Color(0xFF0F172A)),
                          SizedBox(width: 8),
                          Text('Hoạt động gần đây', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Text('Xem tất cả', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0A49B5))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildActivityItem(icon: Icons.check_circle_outline, title: 'Minh Anh (12A1)', time: '3 phút trước', desc: 'Hoàn thành bài thi "Đề thi Thiên nhiên 2024" (9.5 điểm)'),
                  const Divider(height: 24, color: Color(0xFFF1F5F9)),
                  _buildActivityItem(icon: Icons.verified_outlined, title: 'Thầy Hoàng Nam', time: '15 phút trước', desc: 'Đã phê duyệt 12 câu hỏi trắc nghiệm #1042 môn Vật Lý'),
                  const Divider(height: 24, color: Color(0xFFF1F5F9)),
                  _buildActivityItem(icon: Icons.post_add_outlined, title: 'Cô Thu Hà', time: '42 phút trước', desc: 'Tạo mới bộ đề kiểm tra "Giữa kỳ I - Khối 11"'),
                  const Divider(height: 24, color: Color(0xFFF1F5F9)),
                  _buildActivityItem(icon: Icons.person_add_alt_1_outlined, title: 'Hệ thống đồng bộ', time: '1 giờ trước', desc: 'Thêm 45 tài khoản học sinh mới từ danh sách Excel khối 10'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({required IconData icon, required String value, required String label, required Widget trailing}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFEBF2FF), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: const Color(0xFF0A49B5), size: 20),
              ),
              trailing,
            ],
          ),
          const SizedBox(height: 14),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildActivityItem({required IconData icon, required String title, required String time, required String desc}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(radius: 18, backgroundColor: const Color(0xFFEBF2FF), child: Icon(icon, color: const Color(0xFF0A49B5), size: 18)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(time, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                ],
              ),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
            ],
          ),
        ),
      ],
    );
  }
}