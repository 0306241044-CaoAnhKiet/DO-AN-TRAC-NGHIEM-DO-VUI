import 'package:flutter/material.dart';

import '../../viewmodels/nguoi_dung/kham_pha_viewmodel.dart';
import 'man_hinh_lam_bai.dart';
import 'sang_toi.dart';

class ManHinhDanhSachChuDe extends StatefulWidget {
  final String tenNguoiDung;
  final int tongDiem;
  final void Function(MucChuDeKhamPha chuDe)? onChonChuDe;

  const ManHinhDanhSachChuDe({
    super.key,
    this.tenNguoiDung = '',
    this.tongDiem = 0,
    this.onChonChuDe,
  });

  @override
  State<ManHinhDanhSachChuDe> createState() => _ManHinhDanhSachChuDeState();
}

class _ManHinhDanhSachChuDeState extends State<ManHinhDanhSachChuDe> {
  final KhamPhaViewModel _khamPhaVM = KhamPhaViewModel.instance;

  final TextEditingController _timKiemController = TextEditingController();

  bool get _isDark => appThemeNotifier.value == ThemeMode.dark;

  Color get _mauNen =>
      _isDark ? const Color(0xFF181818) : const Color(0xFFF1F5F9);

  Color get _mauThe => _isDark ? const Color(0xFF292929) : Colors.white;

  Color get _mauChu => _isDark ? Colors.white : const Color(0xFF0F172A);

  Color get _mauChuPhu => _isDark ? Colors.white70 : const Color(0xFF64748B);

  Color get _mauVien =>
      _isDark ? const Color(0xFF454545) : const Color(0xFFE2E8F0);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _khamPhaVM.danhSachChuDe.isEmpty) {
        _khamPhaVM.taiDanhSachChuDe();
      }
    });
  }

  @override
  void dispose() {
    _timKiemController.dispose();
    super.dispose();
  }

  void _xuLyVeTrangChinh() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    final bottomBar = context
        .findAncestorWidgetOfExactType<BottomNavigationBar>();

    bottomBar?.onTap?.call(0);
  }

  void _xuLyChonChuDe(MucChuDeKhamPha chuDe) {
    if (widget.onChonChuDe != null) {
      widget.onChonChuDe!(chuDe);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ManHinhLamBai(maChuDe: chuDe.id, tieuDeHienThi: chuDe.tenChuDe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        return ListenableBuilder(
          listenable: _khamPhaVM,
          builder: (context, _) {
            final danhSachChuDe = _khamPhaVM.danhSachHienThi;

            return Scaffold(
              backgroundColor: _mauNen,
              body: SafeArea(
                child: Column(
                  children: [
                    _buildHeaderTieuDe(),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: _xuLyVeTrangChinh,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 13,
                                      color: Color(0xFF1677FF),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Về trang chính',
                                      style: TextStyle(
                                        color: Color(0xFF1677FF),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            _buildThanhTimKiem(),

                            const SizedBox(height: 12),

                            _buildDanhSachBoLoc(),

                            const SizedBox(height: 16),

                            Row(
                              children: [
                                const Icon(
                                  Icons.grid_view_rounded,
                                  color: Color(0xFF1677FF),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tất cả chủ đề',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: _mauChu,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            if (_khamPhaVM.dangTai)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 32),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else if (_khamPhaVM.loiKetNoi != null)
                              _buildLoiKetNoi()
                            else if (danhSachChuDe.isEmpty)
                              _buildDanhSachTrong()
                            else
                              ...danhSachChuDe.map(
                                (chuDe) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _buildTheChuDe(chuDe),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // LỖI KẾT NỐI
  Widget _buildLoiKetNoi() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, color: Colors.red, size: 36),
          const SizedBox(height: 10),
          Text(
            _khamPhaVM.loiKetNoi ?? 'Không thể tải dữ liệu.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFDC2626)),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _khamPhaVM.dangTai
                ? null
                : () => _khamPhaVM.taiDanhSachChuDe(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  // DANH SÁCH TRỐNG
  Widget _buildDanhSachTrong() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        'Không tìm thấy chủ đề phù hợp.',
        textAlign: TextAlign.center,
        style: TextStyle(color: _mauChuPhu),
      ),
    );
  }

  // TIÊU ĐỀ
  Widget _buildHeaderTieuDe() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _mauThe,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        'DANH SÁCH CHỦ ĐỀ',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          color: _mauChu,
        ),
      ),
    );
  }

  // THANH TÌM KIẾM
  Widget _buildThanhTimKiem() {
    return Container(
      decoration: BoxDecoration(
        color: _mauThe,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _timKiemController,
        style: TextStyle(color: _mauChu),
        onChanged: (value) {
          _khamPhaVM.capNhatTimKiem(value);
          setState(() {});
        },
        decoration: InputDecoration(
          hintText: 'Tìm chủ đề, mã chủ đề...',
          hintStyle: TextStyle(color: _mauChuPhu, fontSize: 13),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: _isDark ? Colors.white70 : const Color(0xFF475569),
          ),
          suffixIcon: _timKiemController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded, size: 18, color: _mauChuPhu),
                  onPressed: () {
                    _timKiemController.clear();
                    _khamPhaVM.capNhatTimKiem('');
                    setState(() {});
                  },
                )
              : null,
          filled: true,
          fillColor: _mauThe,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  // BỘ LỌC CHỦ ĐỀ
  Widget _buildDanhSachBoLoc() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _khamPhaVM.danhSachBoLoc.map((boLoc) {
          final dangChon = _khamPhaVM.boLocDangChon == boLoc;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(boLoc),
              selected: dangChon,
              onSelected: (_) => _khamPhaVM.chonBoLoc(boLoc),
              selectedColor: const Color(0xFF1D6CE0),
              backgroundColor: _mauThe,
              showCheckmark: false,
              labelStyle: TextStyle(
                color: dangChon ? Colors.white : _mauChu,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: dangChon ? const Color(0xFF1D6CE0) : _mauVien,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // THẺ CHỦ ĐỀ
  Widget _buildTheChuDe(MucChuDeKhamPha chuDe) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _isDark
            ? const Color(0xFF303030)
            : const Color(0xFFCBD5E1).withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF1D6CE0),
            ),
            child: Icon(chuDe.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chuDe.tenChuDe,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: _mauChu,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Mã chủ đề: ${chuDe.id}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: _mauChuPhu),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.quiz_rounded,
                      color: Color(0xFFEF4444),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    const Text('', style: TextStyle(fontSize: 11.5)),
                    Text(
                      '${chuDe.soCauHoi} câu hỏi',
                      style: const TextStyle(
                        color: Color(0xFFEF6262),
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () => _xuLyChonChuDe(chuDe),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D6CE0),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Chọn chủ đề >',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
