import 'package:flutter/material.dart';

import 'package:ung_dung_do_vui/models/nguoi_dung.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/thong_tin_ca_nhan.dart';
import 'package:ung_dung_do_vui/viewmodels/dang_nhap/dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/man_hinh_lich_su.dart';

import 'package:ung_dung_do_vui/views/nguoi_dung/man_hinh_cai_dat.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/chinh_sua_thong_tin.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/man_hinh_chat_admin.dart';

class ManHinhHoSo extends StatefulWidget {
  const ManHinhHoSo({super.key});

  @override
  State<ManHinhHoSo> createState() => _ManHinhHoSoState();
}

class _ManHinhHoSoState extends State<ManHinhHoSo> {
  final ThongTinCaNhanViewModel _viewModel = ThongTinCaNhanViewModel();

  final TextEditingController _matKhauMoiController = TextEditingController();
  final TextEditingController _xacNhanMatKhauController =
      TextEditingController();
  final TextEditingController _matKhauCuController = TextEditingController();

  bool _anMatKhauCu = true;
  bool _anMatKhauMoi = true;
  bool _anXacNhanMatKhau = true;

  static const Color xanh = Color(0xFF2879E8);

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get nen => _isDark ? const Color(0xFF242424) : const Color(0xFFF0F0F0);

  Color get chu => _isDark ? Colors.white : const Color(0xFF10243A);

  Color get nenThe => _isDark ? const Color(0xFF303030) : Colors.white;

  Color get mauChuPhu => _isDark ? Colors.white70 : const Color(0xFF454557);

  Color get vien => _isDark ? const Color(0xFF555555) : const Color(0xFFCBD7E6);

  NguoiDung get nguoiDung => _viewModel.nguoiDung!;

  @override
  void initState() {
    super.initState();

    final maNguoiDung = DangNhapViewModel.maNguoiDungHienTai;

    if (maNguoiDung != null) {
      _viewModel.layThongTinHoSo(maNguoiDung);
    }
  }

  @override
  void dispose() {
    _matKhauCuController.dispose();
    _matKhauMoiController.dispose();
    _xacNhanMatKhauController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: nen,

          appBar: AppBar(
            backgroundColor: nenThe,
            elevation: 1,
            centerTitle: true,
            iconTheme: IconThemeData(color: chu),
            title: Text(
              'Thông tin cá nhân',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: chu,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                icon: Icon(Icons.settings, size: 36, color: chu),
              ),
              const SizedBox(width: 8),
            ],
          ),

          body: _viewModel.dangTai
              ? const Center(child: CircularProgressIndicator())
              : _viewModel.nguoiDung == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 50,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _viewModel.loi ?? 'Không tìm thấy thông tin hồ sơ!',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: chu),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            final maNguoiDung =
                                DangNhapViewModel.maNguoiDungHienTai;

                            if (maNguoiDung != null) {
                              _viewModel.layThongTinHoSo(maNguoiDung);
                            } else {
                              _thongBao(
                                'Không tìm thấy mã người dùng đăng nhập!',
                              );
                            }
                          },
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(40, 0, 40, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _thongTinNguoiDung(),
                        const SizedBox(height: 52),

                        _tieuDe('Thành tích thi đấu', Icons.auto_graph),
                        const SizedBox(height: 12),

                        _theTongDiem(),
                        const SizedBox(height: 12),

                        _thongKe(),
                        const SizedBox(height: 0),

                        _lichSuTraLoi(),
                        const SizedBox(height: 26),

                        _tieuDe('Tài khoản & Bảo mật', Icons.manage_accounts),
                        const SizedBox(height: 18),

                        _chinhSuaThongTin(),
                        const SizedBox(height: 18),

                        _doiMatKhau(),
                        const SizedBox(height: 28),

                        _nutDangXuat(),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  // THÔNG TIN NGƯỜI DÙNG
  Widget _thongTinNguoiDung() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomRight,
          colors: _isDark
              ? const [Color(0xFF30394A), Color(0xFF3A3540), Color(0xFF303744)]
              : const [Color(0xFFF0EFF8), Color(0xFFF5E8D9), Color(0xFFECEEF5)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        border: Border(
          bottom: BorderSide(
            color: _isDark ? const Color(0xFF53647D) : const Color(0xFFCCD8EE),
            width: 3,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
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
                  child: nguoiDung.anhDaiDien.isNotEmpty
                      ? nguoiDung.anhDaiDien.startsWith('http')
                            ? Image.network(
                                nguoiDung.anhDaiDien,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _anhMacDinh(),
                              )
                            : Image.asset(
                                nguoiDung.anhDaiDien,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _anhMacDinh(),
                              )
                      : _anhMacDinh(),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: xanh,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isDark ? const Color(0xFF303030) : Colors.white,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  nguoiDung.hoTen,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: chu,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ManHinhChatAdmin(maNguoiDung: nguoiDung.maNguoiDung),
                    ),
                  );
                },
                icon: const Icon(Icons.chat_bubble, color: xanh, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            color: _isDark ? const Color(0xFF3A4558) : const Color(0xFFEFF3FF),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      _bieuTuongThongTin(
                        Icons.local_fire_department,
                        const Color(0xFF9C6400),
                        const Color(0xFFF7E6CE),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chuỗi ngày',
                              style: TextStyle(
                                fontSize: 12,
                                color: mauChuPhu,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${nguoiDung.soNgayChuoi} ngày',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: chu,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _bieuTuongThongTin(
                        Icons.emoji_events,
                        xanh,
                        const Color(0xFFDCE5FF),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hạng hiện tại',
                              style: TextStyle(
                                fontSize: 12,
                                color: mauChuPhu,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              nguoiDung.capBac,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _isDark
                                    ? const Color(0xFFFFD180)
                                    : const Color(0xFF9B6500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _anhMacDinh() {
    return Container(
      color: const Color(0xFF263C64),
      child: const Icon(Icons.person, size: 65, color: Colors.white),
    );
  }

  Widget _bieuTuongThongTin(IconData icon, Color mau, Color nenIcon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: nenIcon, shape: BoxShape.circle),
      child: Icon(icon, size: 18, color: mau),
    );
  }

  // TIÊU ĐỀ CÁC KHU VỰC
  Widget _tieuDe(String noiDung, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: xanh, size: 19),
        const SizedBox(width: 5),
        Text(
          noiDung,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: chu,
          ),
        ),
      ],
    );
  }

  // THẺ TỔNG ĐIỂM
  Widget _theTongDiem() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: xanh,
        borderRadius: BorderRadius.circular(30),
        border: const Border(
          bottom: BorderSide(color: Color(0xFF172B69), width: 4),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TỔNG ĐIỂM SỐ HIỆN TẠI',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      nguoiDung.tongDiem.toString().replaceAllMapped(
                        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
                        (match) => '${match[1]},',
                      ),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 5),
                      child: Text(
                        'Điểm',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Row(
                  children: [
                    Icon(Icons.trending_up, color: Colors.white70, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Chiến binh tri thức xuất sắc',
                      style: TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.star, size: 36, color: Color(0xFFFFD43B)),
          ),
        ],
      ),
    );
  }

  // THỐNG KÊ
  Widget _thongKe() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: nenThe,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.12),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _oThongKe(
              Icons.check_circle,
              const Color(0xFF176C27),
              const Color(0xFFCDE1D9),
              'Tỷ lệ trúng',
              '${nguoiDung.tyLeDung.toStringAsFixed(1)}%',
            ),
          ),
          Expanded(
            child: _oThongKe(
              Icons.check_circle_outline,
              xanh,
              const Color(0xFFE3E1FF),
              'Câu đúng',
              '${nguoiDung.cauDung}',
            ),
          ),
          Expanded(
            child: _oThongKe(
              Icons.cancel,
              const Color(0xFFEF6262),
              const Color(0xFFFFDCDC),
              'Câu sai',
              '${nguoiDung.cauSai}',
            ),
          ),
        ],
      ),
    );
  }

  Widget _oThongKe(
    IconData icon,
    Color mau,
    Color nenIcon,
    String tieuDe,
    String giaTri,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: vien, width: 3)),
      ),
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(color: nenIcon, shape: BoxShape.circle),
            child: Icon(icon, size: 17, color: mau),
          ),
          const SizedBox(height: 5),
          Text(
            tieuDe,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: mauChuPhu,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            giaTri,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: _isDark && mau == const Color(0xFF176C27)
                  ? const Color(0xFF81C784)
                  : mau,
            ),
          ),
        ],
      ),
    );
  }

  // LỊCH SỬ TRẢ LỜI
  Widget _lichSuTraLoi() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ManHinhLichSuTraLoi()),
        );
      },
      child: Container(
        width: double.infinity,
        height: 70,
        decoration: BoxDecoration(
          color: nenThe,
          border: Border(bottom: BorderSide(color: vien, width: 3)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 23, color: chu),
            const SizedBox(width: 9),
            Text(
              'Lịch sử trả lời',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: chu,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // CHỈNH SỬA THÔNG TIN
  Widget _chinhSuaThongTin() {
    return InkWell(
      onTap: () async {
        final ketQua = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ManHinhChinhSuaThongTin(
              tenHienThi: nguoiDung.hoTen,
              soDienThoai: nguoiDung.soDienThoai,
              anhDaiDien: nguoiDung.anhDaiDien,
            ),
          ),
        );

        if (!mounted) return;

        if (ketQua == true) {
          final maNguoiDung = DangNhapViewModel.maNguoiDungHienTai;

          if (maNguoiDung != null) {
            await _viewModel.layThongTinHoSo(maNguoiDung);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: nenThe,
          border: Border(bottom: BorderSide(color: vien, width: 3)),
        ),
        child: Row(
          children: [
            _iconTaiKhoan(Icons.badge_outlined, const Color(0xFFDCE9FF), xanh),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chỉnh sửa thông tin cá nhân',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: chu,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Tên hiển thị, số điện thoại',
                    style: TextStyle(fontSize: 14, color: mauChuPhu),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 25, color: mauChuPhu),
          ],
        ),
      ),
    );
  }

  // ĐỔI MẬT KHẨU
  Widget _doiMatKhau() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
      decoration: BoxDecoration(
        color: nenThe,
        border: Border(bottom: BorderSide(color: vien, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconTaiKhoan(Icons.lock_reset, const Color(0xFFDCE9FF), xanh),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đổi mật khẩu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: chu,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Nên sử dụng tối thiểu 8 ký tự an toàn',
                      style: TextStyle(fontSize: 14, color: mauChuPhu),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _nhanMatKhau('Mật khẩu hiện tại'),
          const SizedBox(height: 5),
          _oNhapMatKhau(
            _matKhauCuController,
            'Nhập mật khẩu hiện tại',
            _anMatKhauCu,
            () {
              setState(() {
                _anMatKhauCu = !_anMatKhauCu;
              });
            },
          ),

          const SizedBox(height: 10),

          _nhanMatKhau('Mật khẩu mới'),
          const SizedBox(height: 5),
          _oNhapMatKhau(
            _matKhauMoiController,
            'Nhập mật khẩu mới',
            _anMatKhauMoi,
            () {
              setState(() {
                _anMatKhauMoi = !_anMatKhauMoi;
              });
            },
          ),

          const SizedBox(height: 10),

          _nhanMatKhau('Nhập lại mật khẩu mới'),
          const SizedBox(height: 5),
          _oNhapMatKhau(
            _xacNhanMatKhauController,
            'Xác nhận lại mật khẩu vừa nhập',
            _anXacNhanMatKhau,
            () {
              setState(() {
                _anXacNhanMatKhau = !_anXacNhanMatKhau;
              });
            },
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _viewModel.dangDoiMatKhau ? null : _xuLyDoiMatKhau,
              style: ElevatedButton.styleFrom(
                backgroundColor: xanh,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                  side: const BorderSide(color: Color(0xFF172B69), width: 3),
                ),
              ),
              child: _viewModel.dangDoiMatKhau
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.key, size: 18),
                        SizedBox(width: 7),
                        Text(
                          'Đổi mật khẩu',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nhanMatKhau(String noiDung) {
    return Text(
      noiDung,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: chu),
    );
  }

  Widget _oNhapMatKhau(
    TextEditingController controller,
    String goiY,
    bool anMatKhau,
    VoidCallback doiTrangThai,
  ) {
    return TextField(
      controller: controller,
      obscureText: anMatKhau,
      style: TextStyle(fontSize: 15, color: chu),
      decoration: InputDecoration(
        hintText: goiY,
        hintStyle: TextStyle(
          color: _isDark ? Colors.white54 : const Color(0xFF858397),
          fontSize: 15,
        ),
        filled: true,
        fillColor: _isDark ? const Color(0xFF424242) : const Color(0xFFEFF1FF),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: InputBorder.none,
        suffixIcon: IconButton(
          onPressed: doiTrangThai,
          icon: Icon(
            anMatKhau
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: _isDark ? Colors.white70 : const Color(0xFF4D5060),
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _iconTaiKhoan(IconData icon, Color nenIcon, Color mauIcon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(color: nenIcon, shape: BoxShape.circle),
      child: Icon(icon, color: mauIcon, size: 21),
    );
  }

  // XỬ LÝ ĐỔI MẬT KHẨU
  Future<void> _xuLyDoiMatKhau() async {
    final maNguoiDung = DangNhapViewModel.maNguoiDungHienTai;

    if (maNguoiDung == null) {
      _thongBao('Không tìm thấy mã người dùng!');
      return;
    }

    final ketQua = _viewModel.kiemTraMatKhau(
      matKhauCu: _matKhauCuController.text,
      matKhauMoi: _matKhauMoiController.text,
      xacNhanMatKhau: _xacNhanMatKhauController.text,
    );

    if (ketQua.isNotEmpty) {
      _thongBao(ketQua);
      return;
    }

    final thanhCong = await _viewModel.doiMatKhau(
      maNguoiDung: maNguoiDung,
      matKhauCu: _matKhauCuController.text,
      matKhauMoi: _matKhauMoiController.text,
    );

    if (!mounted) return;

    if (thanhCong) {
      _matKhauCuController.clear();
      _matKhauMoiController.clear();
      _xacNhanMatKhauController.clear();

      _thongBao('Đổi mật khẩu thành công!');
    } else {
      _thongBao(_viewModel.loiDoiMatKhau ?? 'Không thể đổi mật khẩu!');
    }
  }

  // ĐĂNG XUẤT
  Widget _nutDangXuat() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _xacNhanDangXuat,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF6265),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, size: 19),
            SizedBox(width: 7),
            Text(
              'Đăng xuất',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _xacNhanDangXuat() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: nenThe,
          title: Text('Đăng xuất', style: TextStyle(color: chu)),
          content: Text(
            'Bạn có chắc chắn muốn đăng xuất không?',
            style: TextStyle(color: mauChuPhu),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                final int? maNguoiDung =
                    int.tryParse('${_viewModel.nguoiDung?.maNguoiDung ?? ''}') ??
                    DangNhapViewModel.maNguoiDungHienTai;

                await DangNhapViewModel.dangXuat(maNguoiDung);

                if (!mounted) return;

                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const ManHinhDangNhap(),
                  ),
                  (route) => false,
                );
              },
              child: const Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  void _thongBao(String noiDung) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(noiDung), duration: const Duration(seconds: 2)),
    );
  }
}