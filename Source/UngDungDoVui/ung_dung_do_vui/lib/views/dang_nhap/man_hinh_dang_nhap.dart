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

  // Luôn sử dụng màu sáng cho màn hình đăng nhập.
  Color get mauNen => const Color(0xFFCAD3E0);
  Color get mauChu => Colors.black;
  Color get mauChuPhu => const Color(0xFF555B66);
  Color get mauONhap => const Color(0xFFECE8E8);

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
      if (viewModel.loiChung != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(viewModel.loiChung!),
            behavior: SnackBarBehavior.floating,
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

    // Chuyển hướng theo quyền.
    if (viewModel.laQuanTriVien) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DieuHuongQuanTri()),
      );
    } else {
      final maNguoiDung = int.tryParse(
        viewModel.nguoiDung?['maNguoiDung']?.toString() ?? '',
      );

      if (maNguoiDung == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không lấy được mã người dùng!')),
        );
        return;
      }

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

                  // TÊN TÀI KHOẢN HOẶC SỐ ĐIỆN THOẠI
                  TextField(
                    controller: taiKhoanController,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(color: Colors.black),
                    onChanged: (_) {
                      if (viewModel.loiTaiKhoan != null) {
                        setState(() {
                          viewModel.xoaLoiTaiKhoan();
                        });
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Nhập tên tài khoản hoặc số điện thoại ...',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF777777),
                      ),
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
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 1,
                        ),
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

                  // MẬT KHẨU
                  TextField(
                    controller: matKhauController,
                    obscureText: anMatKhau,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(color: Colors.black),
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
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF777777),
                      ),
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
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 1,
                        ),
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
      ),
    );
  }
}
