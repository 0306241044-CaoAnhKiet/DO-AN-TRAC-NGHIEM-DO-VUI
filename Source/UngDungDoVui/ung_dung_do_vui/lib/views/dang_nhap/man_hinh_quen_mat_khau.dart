import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/viewmodels/dang_nhap/quen_mat_khau.dart';

class ManHinhQuenMatKhau extends StatefulWidget {
  const ManHinhQuenMatKhau({super.key});

  @override
  State<ManHinhQuenMatKhau> createState() => _ManHinhQuenMatKhauState();
}

class _ManHinhQuenMatKhauState extends State<ManHinhQuenMatKhau> {
  final QuenMatKhauViewModel viewModel = QuenMatKhauViewModel();

  final TextEditingController soDienThoaiController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController matKhauMoiController = TextEditingController();
  final TextEditingController xacNhanMatKhauController =
      TextEditingController();

  bool anMatKhauMoi = true;
  bool anXacNhanMatKhau = true;
  bool dangXuLy = false;

  final Color mauXanh = const Color(0xFF287BE5);

  // Luôn sử dụng màu sáng.
  Color get mauNen => const Color(0xFFCAD3E0);
  Color get mauChu => Colors.black;
  Color get mauChuPhu => const Color(0xFF555B66);
  Color get mauONhap => const Color(0xFFECE8E8);

  @override
  void dispose() {
    soDienThoaiController.dispose();
    otpController.dispose();
    matKhauMoiController.dispose();
    xacNhanMatKhauController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  // Hiển thị thông báo
  void hienThongBao(String noiDung) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(noiDung)));
  }

  // Gửi mã OTP
  Future<void> guiMa() async {
    if (dangXuLy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      dangXuLy = true;
    });

    final thanhCong = await viewModel.guiMa(soDienThoaiController.text);

    if (!mounted) return;

    setState(() {
      dangXuLy = false;
    });

    if (!thanhCong) {
      hienThongBao(viewModel.loi ?? 'Không thể gửi mã OTP!');
      return;
    }

    hienThongBao('Đã gửi mã OTP đến số điện thoại của bạn!');
  }

  // Xác nhận OTP và đổi mật khẩu
  Future<void> xacNhan() async {
    if (dangXuLy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      dangXuLy = true;
    });

    final thanhCong = await viewModel.xacNhan(
      soDienThoaiController.text,
      otpController.text,
      matKhauMoiController.text,
      xacNhanMatKhauController.text,
    );

    if (!mounted) return;

    setState(() {
      dangXuLy = false;
    });

    if (!thanhCong) {
      hienThongBao(viewModel.loi ?? 'Không thể đổi mật khẩu!');
      return;
    }

    hienThongBao('Đổi mật khẩu thành công!');

    Navigator.pop(context);
  }

  // Tạo ô nhập liệu
  Widget taoONhap({
    required TextEditingController controller,
    required String goiY,
    required IconData bieuTuong,
    bool matKhau = false,
    bool an = false,
    VoidCallback? doiTrangThai,
    TextInputType? kieuNhap,
  }) {
    return TextField(
      controller: controller,
      obscureText: matKhau && an,
      keyboardType: kieuNhap,
      style: TextStyle(color: mauChu),
      decoration: InputDecoration(
        hintText: goiY,
        hintStyle: TextStyle(fontSize: 14, color: mauChuPhu),
        prefixIcon: Icon(bieuTuong, color: const Color(0xFF6596CE), size: 18),
        suffixIcon: matKhau
            ? IconButton(
                onPressed: doiTrangThai,
                icon: Icon(
                  an ? Icons.visibility_off : Icons.visibility,
                  color: mauChuPhu,
                  size: 17,
                ),
              )
            : null,
        filled: true,
        fillColor: mauONhap,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light(),
      child: Scaffold(
        backgroundColor: mauNen,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  // LOGO
                  SizedBox(
                    height: 136,
                    width: 136,
                    child: Image.asset(
                      'lib/assets/image/logoApp.png',
                      fit: BoxFit.contain,
                    ),
                  ),

                  // TIÊU ĐỀ
                  Text(
                    'Quên mật khẩu?',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: mauChu,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // SỐ ĐIỆN THOẠI VÀ NÚT GỬI MÃ
                  Row(
                    children: [
                      Expanded(
                        child: taoONhap(
                          controller: soDienThoaiController,
                          goiY: 'Nhập số điện thoại ...',
                          bieuTuong: Icons.phone_outlined,
                          kieuNhap: TextInputType.phone,
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: dangXuLy ? null : guiMa,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: mauONhap,
                            foregroundColor: mauChu,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: const Text(
                            'Gửi mã',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // MÃ OTP
                  taoONhap(
                    controller: otpController,
                    goiY: 'Nhập mã OTP ...',
                    bieuTuong: Icons.password,
                    kieuNhap: TextInputType.number,
                  ),

                  const SizedBox(height: 10),

                  // MẬT KHẨU MỚI
                  taoONhap(
                    controller: matKhauMoiController,
                    goiY: 'Nhập mật khẩu mới ...',
                    bieuTuong: Icons.lock_outline,
                    matKhau: true,
                    an: anMatKhauMoi,
                    doiTrangThai: () {
                      setState(() {
                        anMatKhauMoi = !anMatKhauMoi;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  // XÁC NHẬN MẬT KHẨU
                  taoONhap(
                    controller: xacNhanMatKhauController,
                    goiY: 'Nhập lại mật khẩu mới ...',
                    bieuTuong: Icons.lock_outline,
                    matKhau: true,
                    an: anXacNhanMatKhau,
                    doiTrangThai: () {
                      setState(() {
                        anXacNhanMatKhau = !anXacNhanMatKhau;
                      });
                    },
                  ),

                  const SizedBox(height: 30),

                  // NÚT XÁC NHẬN
                  SizedBox(
                    width: double.infinity,
                    height: 43,
                    child: ElevatedButton(
                      onPressed: dangXuLy ? null : xacNhan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mauXanh,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: mauXanh,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: dangXuLy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Xác nhận',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ĐĂNG NHẬP
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Đã có tài khoản? ',
                        style: TextStyle(fontSize: 13, color: mauChu),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Đăng nhập',
                          style: TextStyle(fontSize: 13, color: mauXanh),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // QUAY LẠI ĐĂNG NHẬP
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_back, size: 14, color: mauXanh),
                      label: Text(
                        'Quay lại đăng nhập',
                        style: TextStyle(fontSize: 16, color: mauXanh),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
