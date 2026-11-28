import 'package:flutter/material.dart';
import 'dieu_huong_quan_tri.dart';
import '../../viewmodels/quan_tri/tong_quan_viewmodel.dart';
import 'man_hinh_quan_ly_cau_hoi_dap_an.dart';

class ManHinhTongQuan extends StatefulWidget {
  final VoidCallback? onMoTaiKhoan;

  const ManHinhTongQuan({super.key, this.onMoTaiKhoan});

  @override
  ManHinhTongQuanState createState() => ManHinhTongQuanState();
}

class ManHinhTongQuanState extends State<ManHinhTongQuan> {
  late final TongQuanViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = TongQuanViewModel();
    viewModel.taiDuLieu(maAdmin: DieuHuongQuanTri.maQuanTriMacDinh!);
  }

  Future<void> taiLaiDuLieu() async {
    await viewModel.taiDuLieu(
    maAdmin: DieuHuongQuanTri.maQuanTriMacDinh!,
    lamMoi: true,
  );
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  String dinhDangSo(int so) {
    return so.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  String ngayHienTai() {
    final now = DateTime.now();

    const thuTrongTuan = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];

    return '${thuTrongTuan[now.weekday - 1]}, '
        '${now.day} Tháng ${now.month} • '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final mauNenThe = colors.surface;
    final mauChuChinh = colors.onSurface;
    final mauChuPhu = colors.onSurfaceVariant;

    const mauXanh = Color(0xFF0A49B5);

    final mauIcon = theme.brightness == Brightness.dark
        ? const Color(0xFF60A5FA)
        : const Color(0xFF0A49B5);

    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: buildAdminAppBar(
            title: 'Trang Chủ',
            showLogo: true,
            maAdmin: DieuHuongQuanTri.maQuanTriMacDinh!,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0A49B5), Color(0xFF1D6CE0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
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
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF34D399),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'HỆ THỐNG TRỰC TUYẾN 99.9%',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Xin chào, ${viewModel.tenAdmin}!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ngayHienTai(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.verified_user_outlined,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tổng quan hệ thống',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: mauChuChinh,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Theo thời gian thực',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: mauXanh,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Tải lại dữ liệu',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: viewModel.dangTai
                              ? null
                              : () => viewModel.taiDuLieu(maAdmin: DieuHuongQuanTri.maQuanTriMacDinh!),
                          icon: Icon(
                            Icons.refresh,
                            size: 18,
                            color: viewModel.dangTai
                                ? colors.onSurfaceVariant
                                : mauXanh,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (viewModel.dangTai && viewModel.tongQuan == null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: CircularProgressIndicator(color: mauXanh),
                    ),
                  ),

                if (viewModel.loi != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.error.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: colors.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            viewModel.loi!,
                            style: TextStyle(
                              color: colors.onErrorContainer,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => viewModel.taiDuLieu(maAdmin: DieuHuongQuanTri.maQuanTriMacDinh!),
                          icon: Icon(
                            Icons.refresh,
                            color: colors.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.people_outline,
                        value: dinhDangSo(viewModel.tongSoTaiKhoan),
                        label: 'Tổng số tài khoản',
                        colors: colors,
                        mauNenThe: mauNenThe,
                        mauChuChinh: mauChuChinh,
                        mauChuPhu: mauChuPhu,
                        mauIcon: mauIcon,
                        trailing: _buildBadge(
                          text: 'Tài khoản',
                          color: colors.primaryContainer,
                          textColor: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.category_outlined,
                        value: dinhDangSo(viewModel.tongSoChuDe),
                        label: 'Tổng số chủ đề',
                        colors: colors,
                        mauNenThe: mauNenThe,
                        mauChuChinh: mauChuChinh,
                        mauChuPhu: mauChuPhu,
                        mauIcon: mauIcon,
                        trailing: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF16A34A),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                _buildStatCard(
                  icon: Icons.quiz_outlined,
                  value: dinhDangSo(viewModel.tongSoCauHoi),
                  label: 'Câu hỏi trắc nghiệm',
                  colors: colors,
                  mauNenThe: mauNenThe,
                  mauChuChinh: mauChuChinh,
                  mauChuPhu: mauChuPhu,
                  mauIcon: mauIcon,
                  trailing: _buildBadge(
                    text: 'Tổng số',
                    color: colors.surfaceContainerHighest,
                    textColor: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Thao tác nhanh',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: mauChuChinh,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ManHinhQuanLyCauHoiDapAn(
                                onDuLieuThayDoi: taiLaiDuLieu,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: mauXanh,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.add_box_outlined,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Thêm câu hỏi mới',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const Text(
                                'Soạn trắc nghiệm nhanh',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          widget.onMoTaiKhoan?.call();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: mauNenThe,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colors.outlineVariant.withOpacity(0.5),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.manage_accounts_outlined,
                                  color: colors.onSurface,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Quản lý tài khoản',
                                style: TextStyle(
                                  color: mauChuChinh,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                'Học sinh',
                                style: TextStyle(
                                  color: mauChuPhu,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBadge({
    required String text,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required ColorScheme colors,
    required Color mauNenThe,
    required Color mauChuChinh,
    required Color mauChuPhu,
    required Color mauIcon,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: mauNenThe,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: mauIcon, size: 20),
              ),
              trailing,
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: mauChuChinh,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 12, color: mauChuPhu)),
        ],
      ),
    );
  }
}
