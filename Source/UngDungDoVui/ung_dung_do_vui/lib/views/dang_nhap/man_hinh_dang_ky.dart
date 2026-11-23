import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/viewmodels/dang_nhap/dang_ky.dart';

class ManHinhDangKy extends StatefulWidget {
  const ManHinhDangKy({super.key});

  @override
  State<ManHinhDangKy> createState() => _ManHinhDangKyState();
}

class _ManHinhDangKyState extends State<ManHinhDangKy> {
  final TextEditingController taiKhoanController = TextEditingController();
  final TextEditingController soDienThoaiController = TextEditingController();
  final TextEditingController matKhauController = TextEditingController();

  final DangKyViewModel viewModel = DangKyViewModel();

  bool dangXuLy = false;
  bool anMatKhau = true;

  final Color mauXanh = const Color(0xFF287BE5);

  // Luôn sử dụng màu sáng.
  Color get mauNen => const Color(0xFFCAD3E0);
  Color get mauChu => Colors.black;
  Color get mauChuPhu => const Color(0xFF555B66);
  Color get mauONhap => const Color(0xFFECE8E8);

  @override
  void dispose() {
    taiKhoanController.dispose();
    soDienThoaiController.dispose();
    matKhauController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> dangKy() async {
    if (dangXuLy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      dangXuLy = true;
    });

    final thanhCong = await viewModel.dangKy(
      taiKhoanController.text,
      soDienThoaiController.text,
      matKhauController.text,
    );

    if (!mounted) return;

    setState(() {
      dangXuLy = false;
    });

    if (!thanhCong) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.loi ?? 'Đăng ký thất bại!')),
      );
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đăng ký thành công!')));

    Navigator.pop(context);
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
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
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
                    'Đăng ký',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: mauChu,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    'Tạo tài khoản Đố vui miễn phí !',
                    style: TextStyle(fontSize: 20, color: mauChuPhu),
                  ),

                  const SizedBox(height: 30),

                  // TÊN TÀI KHOẢN
                  TextField(
                    controller: taiKhoanController,
                    style: TextStyle(color: mauChu),
                    decoration: InputDecoration(
                      hintText: 'Nhập tên tài khoản hoặc số điện thoại ...',
                      hintStyle: TextStyle(fontSize: 14, color: mauChuPhu),
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF6596CE),
                        size: 18,
                      ),
                      filled: true,
                      fillColor: mauONhap,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // SỐ ĐIỆN THOẠI
                  TextField(
                    controller: soDienThoaiController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: mauChu),
                    decoration: InputDecoration(
                      hintText: 'Nhập số điện thoại ...',
                      hintStyle: TextStyle(fontSize: 14, color: mauChuPhu),
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        color: Color(0xFF6596CE),
                        size: 18,
                      ),
                      filled: true,
                      fillColor: mauONhap,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // MẬT KHẨU
                  TextField(
                    controller: matKhauController,
                    obscureText: anMatKhau,
                    style: TextStyle(color: mauChu),
                    decoration: InputDecoration(
                      hintText: 'Nhập mật khẩu',
                      hintStyle: TextStyle(fontSize: 14, color: mauChuPhu),
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Color(0xFF6596CE),
                        size: 18,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            anMatKhau = !anMatKhau;
                          });
                        },
                        icon: Icon(
                          anMatKhau ? Icons.visibility_off : Icons.visibility,
                          color: mauChuPhu,
                          size: 18,
                        ),
                      ),
                      filled: true,
                      fillColor: mauONhap,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 38),

                  // NÚT ĐĂNG KÝ
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: dangXuLy ? null : dangKy,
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
                              height: 23,
                              width: 23,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Đăng ký',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // QUAY LẠI ĐĂNG NHẬP
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Đã có tài khoản? ',
                        style: TextStyle(fontSize: 11, color: mauChu),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Đăng nhập',
                          style: TextStyle(
                            fontSize: 13,
                            color: mauXanh,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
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
