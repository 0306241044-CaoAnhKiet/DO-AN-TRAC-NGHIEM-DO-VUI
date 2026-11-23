import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/thong_tin_ca_nhan.dart';
import 'package:ung_dung_do_vui/viewmodels/dang_nhap/dang_nhap.dart';

import 'sang_toi.dart';

class ManHinhChinhSuaThongTin extends StatefulWidget {
  final String tenHienThi;
  final String soDienThoai;
  final String? anhDaiDien;

  const ManHinhChinhSuaThongTin({
    super.key,
    this.tenHienThi = '',
    this.soDienThoai = '',
    this.anhDaiDien,
  });

  @override
  State<ManHinhChinhSuaThongTin> createState() =>
      _ManHinhChinhSuaThongTinState();
}

class _ManHinhChinhSuaThongTinState extends State<ManHinhChinhSuaThongTin> {
  final TextEditingController _tenController = TextEditingController();
  final TextEditingController _sdtController = TextEditingController();

  final ThongTinCaNhanViewModel _viewModel = ThongTinCaNhanViewModel();

  static const Color xanh = Color(0xFF2879E8);

  bool get _isDark => appThemeNotifier.value == ThemeMode.dark;

  Color get mauNen =>
      _isDark ? const Color(0xFF181818) : const Color(0xFFD9D9D9);

  Color get mauThe =>
      _isDark ? const Color(0xFF292929) : const Color(0xFFEAE6E6);

  Color get mauChu => _isDark ? Colors.white : Colors.black;

  Color get mauChuNhap => _isDark ? Colors.white : const Color(0xFF263C64);

  Color get mauGoiY => _isDark ? Colors.white54 : const Color(0xFF555568);

  @override
  void initState() {
    super.initState();
    _tenController.text = widget.tenHienThi;
    _sdtController.text = widget.soDienThoai;
  }

  @override
  void dispose() {
    _tenController.dispose();
    _sdtController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        return Scaffold(
          backgroundColor: mauNen,
          body: SafeArea(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 0),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                color: mauNen,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 22),

                  // ẢNH ĐẠI DIỆN
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFF5836B9),
                              Color(0xFF42B8C9),
                              Color(0xFFD68B50),
                            ],
                          ),
                        ),
                        child: ClipOval(
                          child:
                              widget.anhDaiDien != null &&
                                  widget.anhDaiDien!.isNotEmpty
                              ? Image.asset(
                                  widget.anhDaiDien!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _anhMacDinh(),
                                )
                              : _anhMacDinh(),
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: GestureDetector(
                          onTap: _chonAnh,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: xanh,
                              shape: BoxShape.circle,
                              border: Border.all(color: mauNen, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  GestureDetector(
                    onTap: _chonAnh,
                    child: const Text(
                      'Đổi ảnh đại diện',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: xanh,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // TÊN HIỂN THỊ
                  _nhanNhap('Tên hiển thị'),
                  const SizedBox(height: 7),
                  _oNhap(
                    controller: _tenController,
                    goiY: 'Nhập tên hiển thị',
                    icon: Icons.person_outline,
                  ),

                  const SizedBox(height: 10),

                  // SỐ ĐIỆN THOẠI
                  _nhanNhap('Số điện thoại'),
                  const SizedBox(height: 7),
                  _oNhap(
                    controller: _sdtController,
                    goiY: 'Nhập số điện thoại',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 32),

                  // NÚT LƯU
                  SizedBox(
                    width: 178,
                    height: 34,
                    child: AnimatedBuilder(
                      animation: _viewModel,
                      builder: (context, child) {
                        return ElevatedButton(
                          onPressed: _viewModel.dangCapNhatHoSo
                              ? null
                              : _luuThayDoi,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: xanh,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: xanh.withValues(
                              alpha: 0.6,
                            ),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: _viewModel.dangCapNhatHoSo
                              ? const SizedBox(
                                  width: 19,
                                  height: 19,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Lưu thay đổi',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 9),

                  // NÚT HỦY
                  SizedBox(
                    width: 178,
                    height: 34,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isDark
                            ? const Color(0xFF555555)
                            : const Color(0xFFAAAAAA),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Text(
                        'Hủy',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _anhMacDinh() {
    return Container(
      color: const Color(0xFF263C64),
      child: const Icon(Icons.person, size: 65, color: Colors.white),
    );
  }

  Widget _nhanNhap(String noiDung) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        noiDung,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: mauChu,
        ),
      ),
    );
  }

  Widget _oNhap({
    required TextEditingController controller,
    required String goiY,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: mauThe,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(fontSize: 14, color: mauChuNhap),
        decoration:
            InputDecoration(
              hintText: goiY,
              hintStyle: TextStyle(fontSize: 14, color: mauGoiY),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: Color(0xFF6195D0),
                size: 27,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 17),
            ).copyWith(
              prefixIcon: Icon(icon, color: const Color(0xFF6195D0), size: 27),
            ),
      ),
    );
  }

  void _chonAnh() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chức năng chọn ảnh đang chờ kết nối.')),
    );
  }

  Future<void> _luuThayDoi() async {
    final ten = _tenController.text.trim();
    final sdt = _sdtController.text.trim();

    // Chỉ gửi những trường thực sự thay đổi
    final tenMoi = ten == widget.tenHienThi.trim() ? null : ten;
    final sdtMoi = sdt == widget.soDienThoai.trim() ? null : sdt;

    if (tenMoi == null && sdtMoi == null) {
      _thongBao('Bạn chưa thay đổi thông tin nào!');
      return;
    }

    if (tenMoi != null && tenMoi.isEmpty) {
      _thongBao('Tên hiển thị không được để trống!');
      return;
    }

    if (sdtMoi != null && sdtMoi.isEmpty) {
      _thongBao('Số điện thoại không được để trống!');
      return;
    }

    if (sdtMoi != null && !RegExp(r'^[0-9]{9,15}$').hasMatch(sdtMoi)) {
      _thongBao('Số điện thoại phải có từ 9 đến 15 chữ số!');
      return;
    }

    final maNguoiDung = DangNhapViewModel.maNguoiDungHienTai;

    if (maNguoiDung == null) {
      _thongBao('Không tìm thấy mã người dùng!');
      return;
    }

    final thanhCong = await _viewModel.capNhatThongTinHoSo(
      maNguoiDung: maNguoiDung,
      tenHienThi: tenMoi,
      soDienThoai: sdtMoi,
    );

    if (!mounted) return;

    if (thanhCong) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cập nhật thông tin thành công!')),
      );

      Navigator.pop(context, true);
    } else {
      _thongBao(_viewModel.loiCapNhatHoSo ?? 'Không thể cập nhật thông tin!');
    }
  }

  void _thongBao(String noiDung) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(noiDung)));
  }
}
