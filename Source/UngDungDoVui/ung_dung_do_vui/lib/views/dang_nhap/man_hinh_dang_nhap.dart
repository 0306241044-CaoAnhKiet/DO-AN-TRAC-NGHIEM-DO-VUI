import 'package:flutter/material.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_dang_ky.dart';
import 'package:ung_dung_do_vui/views/dang_nhap/man_hinh_quen_mat_khau.dart';
import 'package:ung_dung_do_vui/viewmodels/dang_nhap/dang_nhap.dart';
import 'package:ung_dung_do_vui/views/nguoi_dung/dieu_huong_nguoi_dung.dart';
import 'package:ung_dung_do_vui/views/quan_tri/dieu_huong_quan_tri.dart';

class ManHinhDangNhap extends StatefulWidget {
  const ManHinhDangNhap({super.key});

  @override
  State<ManHinhDangNhap> createState() => _ManHinhDangNhapState();
}

class _ManHinhDangNhapState extends State<ManHinhDangNhap> {
  final TextEditingController taiKhoanController = TextEditingController();
  final TextEditingController matKhauController = TextEditingController();
  final DangNhapViewModel viewModel = DangNhapViewModel();

  bool dangXuLy = false;
  bool anMatKhau = true;

  final Color mauXanh = const Color(0xFF287BE5);

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get mauNen =>
      _isDark ? const Color(0xFF181818) : const Color(0xFFCAD3E0);

  Color get mauChu => _isDark ? Colors.white : Colors.black;

  Color get mauChuPhu => _isDark ? Colors.white70 : const Color(0xFF555B66);

  Color get mauONhap =>
      _isDark ? const Color(0xFF303030) : const Color(0xFFECE8E8);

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

    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    setState(() {
      dangXuLy = true;
    });

    final thanhCong = await viewModel.dangNhap(
      taiKhoanController.text,
      matKhauController.text,
    );

    if (!mounted) return;

    setState(() {
      dangXuLy = false;
    });

    if (!thanhCong) {
      // Nếu lỗi thuộc về từng trường nhập (Ngoại lệ 4a) thì UI đã tự hiển thị dưới ô nhập
      if (viewModel.loiChung != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.loiChung!),
            behavior: SnackBarBehavior.floating,
            // Ngoại lệ 4d: Cho phép thử lại khi mất kết nối / lỗi hệ thống
            action: viewModel.laLoiKetNoi
                ? SnackBarAction(
                    label: 'Thử lại',
                    textColor: Colors.amberAccent,
                    onPressed: dangNhap,
                  )
                : null,
          ),
        );
      }
      return;
    }
    // Bước 5: Chuyển hướng theo quyền (Quản trị viên hoặc Người dùng)
    if (viewModel.laQuanTriVien) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DieuHuongQuanTri()),
      );
    } else {
      // Lấy mã người dùng từ dữ liệu đăng nhập API
      final maNguoiDung = int.tryParse(
        viewModel.nguoiDung?['maNguoiDung']?.toString() ?? '',
      );

      if (maNguoiDung == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không lấy được mã người dùng!')),
        );
        return;
      }

      // Lưu mã người dùng hiện tại
      DieuHuongNguoiDung.maNguoiDungMacDinh = maNguoiDung;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              DieuHuongNguoiDung(maNguoiDungHienTai: maNguoiDung),
        ),
      );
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
                Text(
                  'Đăng Nhập',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: mauChu,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  'Chào mừng bạn quay trở lại Đố Vui',
                  style: TextStyle(fontSize: 20, color: mauChuPhu),
                ),

                const SizedBox(height: 30),

                // Ô TÊN TÀI KHOẢN HOẶC SỐ ĐIỆN THOẠI
                TextField(
                  controller: taiKhoanController,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) {
                    if (viewModel.loiTaiKhoan != null) {
                      setState(() {
                        viewModel.xoaLoiTaiKhoan();
                      });
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Nhập tên tài khoản hoặc số điện thoại ...',
                    hintStyle: const TextStyle(fontSize: 14),
                    errorText: viewModel.loiTaiKhoan,
                    errorMaxLines: 2,
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: Color(0xFF6596CE),
                      size: 20,
                    ),
                    filled: true,
                    fillColor: mauONhap,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide.none,
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: Colors.red, width: 1),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Ô MẬT KHẨU
                TextField(
                  controller: matKhauController,
                  obscureText: anMatKhau,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => dangNhap(),
                  onChanged: (_) {
                    if (viewModel.loiMatKhau != null) {
                      setState(() {
                        viewModel.xoaLoiMatKhau();
                      });
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Nhập mật khẩu',
                    hintStyle: const TextStyle(fontSize: 14),
                    errorText: viewModel.loiMatKhau,
                    errorMaxLines: 2,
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
                        color: mauChuPhu,
                        size: 19,
                      ),
                    ),
                    filled: true,
                    fillColor: mauONhap,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide.none,
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: Colors.red, width: 1),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                        color: Colors.red,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // QUÊN MẬT KHẨU (Ngoại lệ 3a)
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

                // ĐĂNG KÝ (Ngoại lệ 3b)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Chưa có tài khoản? ',
                      style: TextStyle(fontSize: 13, color: mauChu),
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
