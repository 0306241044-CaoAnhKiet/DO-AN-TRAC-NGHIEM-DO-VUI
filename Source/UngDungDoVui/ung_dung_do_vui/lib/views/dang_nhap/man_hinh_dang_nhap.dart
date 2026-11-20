import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_dang_ky.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_quen_mat_khau.dart';
import 'package:ung_dung_do_vui/viewmodels/dang_nhap/dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/dieu_huong_nguoi_dung.dart';
import 'package:ung_dung_do_vui/models/nguoi_dung.dart';
import 'package:ung_dung_do_vui/viewmodels/nguoi_dung/diem_danh_viewmodel.dart';

class ManHinhDangNhap extends StatefulWidget {
  const ManHinhDangNhap({super.key});

  @override
  State<ManHinhDangNhap> createState() => _ManHinhDangNhapState();
}

class _ManHinhDangNhapState extends State<ManHinhDangNhap> {
  final TextEditingController taiKhoanController = TextEditingController();
  final TextEditingController matKhauController = TextEditingController();
  bool dangXuLy = false;
  final DangNhapViewModel viewModel = DangNhapViewModel();

  bool anMatKhau = true;

  final Color mauNen = const Color(0xFFCAD3E0);
  final Color mauXanh = const Color(0xFF287BE5);

  @override
  void dispose() {
    taiKhoanController.dispose();
    matKhauController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  // Xử lý đăng nhập bằng API
  Future<void> dangNhap() async {
    if (dangXuLy) return;

    setState(() {
      dangXuLy = true;
    });

    try {
      final thanhCong = await viewModel.dangNhap(
        taiKhoanController.text,
        matKhauController.text,
      );

      if (!mounted) return;

      if (!thanhCong) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(viewModel.loi ?? 'Đăng nhập thất bại!')),
        );
        return;
      }

      // Lấy thông tin người dùng từ API đăng nhập
      final thongTin = NguoiDung.fromJson(viewModel.nguoiDung!);

      // Lưu người dùng và token
      final diemDanhVM = DiemDanhViewModel.instance;

      diemDanhVM.capNhatNguoiDung(thongTin, viewModel.token!);

      // Tải hồ sơ đầy đủ từ SQL Server
      await diemDanhVM.taiThongTinNguoiDung();

      if (!mounted) return;

      // Chuyển sang trang chủ
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DieuHuongNguoiDung()),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải thông tin người dùng: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          dangXuLy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                const Text(
                  'Đăng Nhập',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 2),

                const Text(
                  'Chào mừng bạn quay trở lại Đố Vui',
                  style: TextStyle(fontSize: 20, color: Color(0xFF555B66)),
                ),

                const SizedBox(height: 30),

                // Ô TÊN TÀI KHOẢN
                TextField(
                  controller: taiKhoanController,
                  decoration: InputDecoration(
                    hintText: 'Nhập tên tài khoản hoặc số điện thoại ...',
                    hintStyle: const TextStyle(fontSize: 14),
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: Color(0xFF6596CE),
                      size: 20,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFECE8E8),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Ô MẬT KHẨU
                TextField(
                  controller: matKhauController,
                  obscureText: anMatKhau,
                  decoration: InputDecoration(
                    hintText: 'Nhập mật khẩu',
                    hintStyle: const TextStyle(fontSize: 14),
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: Color(0xFF6596CE),
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          anMatKhau = !anMatKhau;
                        });
                      },
                      icon: Icon(
                        anMatKhau ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                        size: 19,
                      ),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFECE8E8),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // QUÊN MẬT KHẨU
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ManHinhQuenMatKhau(),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Quên mật khẩu ?',
                      style: TextStyle(fontSize: 14, color: mauXanh),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // NÚT ĐĂNG NHẬP
                SizedBox(
                  width: double.infinity,
                  height: 43,
                  child: ElevatedButton(
                    onPressed: dangXuLy ? null : dangNhap,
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
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Đăng nhập',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 18),

                // ĐĂNG KÝ
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Chưa có tài khoản? ',
                      style: TextStyle(fontSize: 13, color: Colors.black),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ManHinhDangKy(),
                          ),
                        );
                      },
                      child: Text(
                        'Đăng ký',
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
    );
  }
}
