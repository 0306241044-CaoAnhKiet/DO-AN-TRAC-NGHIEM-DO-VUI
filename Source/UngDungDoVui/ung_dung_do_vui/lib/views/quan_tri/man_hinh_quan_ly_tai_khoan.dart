
import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/nguoi_dung.dart';
import '../../viewmodels/quan_tri/nguoi_dung_viewmodel.dart';
import 'dieu_huong_quan_tri.dart';

class ManHinhQuanLyTaiKhoan extends StatefulWidget {
  const ManHinhQuanLyTaiKhoan({super.key});

  @override
  State<ManHinhQuanLyTaiKhoan> createState() =>
      _ManHinhQuanLyTaiKhoanState();
}

class _ManHinhQuanLyTaiKhoanState
    extends State<ManHinhQuanLyTaiKhoan> {
  static const Color xanhChinh = Color(0xFF0A49B5);

  final NguoiDungViewModel _viewModel = NguoiDungViewModel();
  final TextEditingController _searchController =
      TextEditingController();

  Timer? _debounce;

  Color get _mauNen => Theme.of(context).scaffoldBackgroundColor;
  Color get _mauThe => Theme.of(context).colorScheme.surface;
  Color get _mauChu => Theme.of(context).colorScheme.onSurface;
  Color get _mauChuPhu =>
      Theme.of(context).colorScheme.onSurfaceVariant;
  Color get _mauNenPhu =>
      Theme.of(context).colorScheme.surfaceContainerHighest;
  Color get _mauVien => Theme.of(context).dividerColor;

  @override
  void initState() {
    super.initState();

    _viewModel.addListener(_capNhatGiaoDien);
    _viewModel.taiTatCa();
  }

  void _capNhatGiaoDien() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _viewModel.removeListener(_capNhatGiaoDien);
    _viewModel.dispose();
    super.dispose();
  }


  void _xuLyTimKiem(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        _viewModel.timKiem(value);
      }
    });
  }

  void _thongBao(String noiDung, {bool loi = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(noiDung),
        backgroundColor: loi ? Colors.red.shade700 : xanhChinh,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  Future<void> _hienThiPopupKhoaTaiKhoan(
    NguoiDung nguoiDung,
  ) async {
    int luaChon = 7;

    final ketQua = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return StatefulBuilder(
          builder: (context, setPopupState) {
            return AlertDialog(
              backgroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Khóa tài khoản',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: xanhChinh,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bạn muốn khóa tài khoản '
                    '${nguoiDung.tenHienThi} trong bao lâu?',
                    style: TextStyle(color: colors.onSurface),
                  ),
                  const SizedBox(height: 16),
                  _radioKhoa(
                    value: 7,
                    groupValue: luaChon,
                    title: '7 ngày',
                    onChanged: (value) {
                      setPopupState(() => luaChon = value);
                    },
                  ),
                  _radioKhoa(
                    value: 30,
                    groupValue: luaChon,
                    title: '30 ngày',
                    onChanged: (value) {
                      setPopupState(() => luaChon = value);
                    },
                  ),
                  _radioKhoa(
                    value: 0,
                    groupValue: luaChon,
                    title: 'Vĩnh viễn',
                    onChanged: (value) {
                      setPopupState(() => luaChon = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: xanhChinh,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext, luaChon);
                  },
                  child: const Text('Xác nhận khóa'),
                ),
              ],
            );
          },
        );
      },
    );

    if (ketQua == null || !mounted) return;

    final int? soNgay = ketQua == 0 ? null : ketQua;

    final thanhCong = await _viewModel.khoaTaiKhoan(
      nguoiDung.maNguoiDung,
      soNgay,
    );

    if (!mounted) return;

    if (thanhCong) {
      _thongBao('Đã khóa tài khoản ${nguoiDung.tenHienThi}.');
    } else {
      _thongBao(
        _viewModel.loi ?? 'Không thể khóa tài khoản.',
        loi: true,
      );
    }
  }

  Widget _radioKhoa({
    required int value,
    required int groupValue,
    required String title,
    required ValueChanged<int> onChanged,
  }) {
    return RadioListTile<int>(
      value: value,
      groupValue: groupValue,
      activeColor: xanhChinh,
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }


  Future<void> _hienThiPopupMoKhoa(
    NguoiDung nguoiDung,
  ) async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Mở khóa tài khoản',
            style: TextStyle(
              color: xanhChinh,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Bạn có chắc muốn mở khóa tài khoản '
            '${nguoiDung.tenHienThi} không?',
            style: TextStyle(color: colors.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: xanhChinh,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Mở khóa'),
            ),
          ],
        );
      },
    );

    if (xacNhan != true || !mounted) return;

    final thanhCong = await _viewModel.moKhoaTaiKhoan(
      nguoiDung.maNguoiDung,
    );

    if (!mounted) return;

    if (thanhCong) {
      _thongBao('Đã mở khóa tài khoản ${nguoiDung.tenHienThi}.');
    } else {
      _thongBao(
        _viewModel.loi ?? 'Không thể mở khóa tài khoản.',
        loi: true,
      );
    }
  }


  Future<void> _hienThiPopupXoaTaiKhoan(
    NguoiDung nguoiDung,
  ) async {
    final xacNhan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Xóa tài khoản',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Bạn có chắc muốn xóa tài khoản '
            '${nguoiDung.tenHienThi} không?\n\n'
            'Tài khoản sẽ được ẩn khỏi danh sách quản lý. '
            'Lịch sử làm bài vẫn được giữ lại.',
            style: TextStyle(color: colors.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xóa tài khoản'),
            ),
          ],
        );
      },
    );

    if (xacNhan != true || !mounted) return;

    final thanhCong = await _viewModel.xoaTaiKhoan(
      nguoiDung.maNguoiDung,
    );

    if (!mounted) return;

    if (thanhCong) {
      _thongBao('Đã xóa tài khoản ${nguoiDung.tenHienThi}.');
    } else {
      _thongBao(
        _viewModel.loi ?? 'Không thể xóa tài khoản.',
        loi: true,
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mauNen,
      appBar: buildAdminAppBar(title: 'Tài Khoản'),
      body: RefreshIndicator(
        color: xanhChinh,
        onRefresh: () => _viewModel.taiTatCa(),
        child: _buildNoiDung(),
      ),
    );
  }

  Widget _buildNoiDung() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildThongKe(),
        const SizedBox(height: 20),

        _buildTimKiem(),
        const SizedBox(height: 14),

        _buildBoLoc(),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: Text(
                'Danh sách thành viên',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _mauChu,
                ),
              ),
            ),
            Text(
              '$_viewModelTongSo tài khoản',
              style: TextStyle(
                color: _mauChuPhu,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (_viewModel.dangTai)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(
              child: CircularProgressIndicator(color: xanhChinh),
            ),
          )
        else if (_viewModel.loi != null &&
            _viewModel.danhSach.isEmpty)
          _buildLoi()
        else if (_viewModel.danhSach.isEmpty)
          _buildKhongCoDuLieu()
        else
          ..._viewModel.danhSach.map(_buildUserCard),

        if (!_viewModel.dangTai &&
            _viewModel.danhSach.isNotEmpty)
          _buildPhanTrang(),

        const SizedBox(height: 24),
      ],
    );
  }

  int get _viewModelTongSo => _viewModel.tongSo;

Widget _buildThongKe() {
  return Row(
    children: [
      Expanded(
        flex: 1,
        child: _buildStatCard(
          title: 'Tổng TK',
          value: _viewModel.tongTaiKhoan,
          icon: Icons.people_alt_rounded,
          color: xanhChinh,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 1,
        child: _buildStatCard(
          title: 'Hoạt động',
          value: _viewModel.dangHoatDong,
          icon: Icons.check_circle_rounded,
          color: Colors.green,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 1,
        child: _buildStatCard(
          title: 'Đang khóa',
          value: _viewModel.dangBiKhoa,
          icon: Icons.lock_rounded,
          color: Colors.red,
        ),
      ),
    ],
  );
}
Widget _buildStatCard({
  required String title,
  required int value,
  required IconData icon,
  required Color color,
  bool fullWidth = false,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 4,
      vertical: 12,
    ),
    decoration: BoxDecoration(
      color: _mauThe,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 5,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value.toString(),
          maxLines: 1,
          style: TextStyle(
            color: _mauChu,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            style: TextStyle(
              color: _mauChuPhu,
              fontSize: 11,
            ),
          ),
        ),
      ],
    ),
  );
}

  Widget _buildTimKiem() {
    return TextField(
      controller: _searchController,
      onChanged: _xuLyTimKiem,
      style: TextStyle(color: _mauChu),
      decoration: InputDecoration(
        hintText: 'Tìm theo tên, @username, SĐT hoặc mã #ID...',
        hintStyle: TextStyle(color: _mauChuPhu),
        prefixIcon: const Icon(
          Icons.search,
          color: xanhChinh,
        ),
        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                icon: Icon(Icons.close, color: _mauChuPhu),
                onPressed: () {
                  _debounce?.cancel();
                  _searchController.clear();
                  _viewModel.timKiem('');
                },
              ),
        filled: true,
        fillColor: _mauThe,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }


  Widget _buildBoLoc() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip('Tất cả', 'all'),
          const SizedBox(width: 8),
          _buildFilterChip('Hoạt động', 'active'),
          const SizedBox(width: 8),
          _buildFilterChip('Đã khóa', 'locked'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String title, String value) {
    final selected = _viewModel.trangThaiLoc == value;

    return ChoiceChip(
      label: Text(title),
      selected: selected,
      onSelected: (_) => _viewModel.locTrangThai(value),
      selectedColor: xanhChinh,
      backgroundColor: _mauThe,
      labelStyle: TextStyle(
        color: selected ? Colors.white : _mauChu,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: selected ? xanhChinh : _mauVien,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }


  Widget _buildUserCard(NguoiDung user) {
    final dangHoatDong = user.trangThai;

    final ten = user.tenHienThi.isEmpty
        ? user.tenTaiKhoan
        : user.tenHienThi;

    final avatarText = ten.isNotEmpty
        ? ten.trim().characters.first.toUpperCase()
        : 'U';

    final mauTrangThai =
        dangHoatDong ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              Theme.of(context).brightness == Brightness.dark
                  ? 0.15
                  : 0.04,
            ),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
      
          Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: const Color(0xFF62A5F9),
                    backgroundImage: user.anhDaiDien.isNotEmpty
                        ? NetworkImage(user.anhDaiDien)
                        : null,
                    child: user.anhDaiDien.isEmpty
                        ? Text(
                            avatarText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: mauTrangThai,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _mauThe,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ten,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: _mauChu,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: xanhChinh.withOpacity(
                          Theme.of(context).brightness ==
                                  Brightness.dark
                              ? 0.22
                              : 0.09,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        user.maHienThi,
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).brightness ==
                                  Brightness.dark
                              ? const Color(0xFF93C5FD)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: _mauNenPhu,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Column(
              children: [
         
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trạng thái',
                            style: TextStyle(
                              color: _mauChuPhu,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: dangHoatDong
                                  ? const Color(0xFF00875A)
                                  : Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? const Color(0xFF632D32)
                                      : const Color(0xFFFFDAD6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: dangHoatDong
                                      ? Colors.white
                                      : Colors.red,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  dangHoatDong
                                      ? 'Hoạt động'
                                      : 'Tạm khóa',
                                  style: TextStyle(
                                    color: dangHoatDong
                                        ? Colors.white
                                        : Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? const Color(0xFFFFB4AB)
                                            : Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

              
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Điểm',
                            style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? const Color(0xFF93C5FD)
                                  : const Color(0xFF0758D5),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            user.diemSo.toString(),
                            style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? const Color(0xFF93C5FD)
                                  : const Color(0xFF0758D5),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Divider(
                  height: 1,
                  thickness: 0.8,
                  color: _mauVien,
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildMiniStat(
                        'Đã làm',
                        user.soBaiDaLam,
                        Icons.assignment_outlined,
                        color: _mauChu,
                      ),
                    ),
                    Expanded(
                      child: _buildMiniStat(
                        'Đúng',
                        user.soCauDung,
                        Icons.check_circle_outline,
                        color: const Color(0xFF00875A),
                      ),
                    ),
                    Expanded(
                      child: _buildMiniStat(
                        'Sai',
                        user.soCauSai,
                        Icons.cancel_outlined,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 13),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (dangHoatDong)
                _buildActionBtn(
                  title: 'Khóa',
                  icon: Icons.lock_outline,
                  color: Colors.red.shade700,
                  onPressed: () {
                    _hienThiPopupKhoaTaiKhoan(user);
                  },
                )
              else
                _buildActionBtn(
                  title: 'Mở khóa',
                  icon: Icons.lock_open_outlined,
                  color: xanhChinh,
                  onPressed: () {
                    _hienThiPopupMoKhoa(user);
                  },
                ),

              const SizedBox(width: 9),

              _buildActionBtn(
                title: 'Xóa',
                icon: Icons.delete_outline,
                color: Colors.red.shade800,
                onPressed: () {
                  _hienThiPopupXoaTaiKhoan(user);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(
    String title,
    int value,
    IconData icon, {
    Color color = xanhChinh,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: _mauChu,
                ),
              ),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _mauChuPhu,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionBtn({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 38,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(
            color: color.withOpacity(0.35),
            width: 1,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 0,
          ),
          minimumSize: const Size(0, 38),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildPhanTrang() {
    final current = _viewModel.trangHienTai;
    final totalPages = _viewModel.tongSoTrang;

    if (totalPages <= 1) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: current > 1
                ? () => _viewModel.taiDanhSach(page: current - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            color: xanhChinh,
          ),

          Text(
            'Trang $current / $totalPages',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _mauChu,
            ),
          ),

          IconButton(
            onPressed: current < totalPages
                ? () => _viewModel.taiDanhSach(page: current + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
            color: xanhChinh,
          ),
        ],
      ),
    );
  }


  Widget _buildLoi() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 40,
          ),
          const SizedBox(height: 10),
          Text(
            _viewModel.loi ?? 'Có lỗi xảy ra.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _mauChu),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _viewModel.taiTatCa(),
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }


  Widget _buildKhongCoDuLieu() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 45,
            color: _mauChuPhu,
          ),
          const SizedBox(height: 10),
          Text(
            'Không tìm thấy tài khoản nào.',
            style: TextStyle(color: _mauChuPhu),
          ),
        ],
      ),
    );
  }
}
