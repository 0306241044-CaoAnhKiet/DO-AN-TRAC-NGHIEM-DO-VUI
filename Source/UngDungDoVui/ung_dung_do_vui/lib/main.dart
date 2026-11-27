import 'package:flutter/material.dart';
import 'viewmodels/dang_nhap/dang_nhap.dart';
import 'views/dang_nhap/man_hinh_dang_nhap.dart';
import 'views/nguoi_dung/dieu_huong_nguoi_dung.dart';
import 'views/quan_tri/dieu_huong_quan_tri.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Kiểm tra trạng thái đăng nhập đã lưu trên máy
  Widget manHinhKhoiDau = const ManHinhDangNhap();
  final phien = await DangNhapViewModel.khoiPhucPhienDangNhap();

  if (phien != null) {
    final int? maNguoiDung = phien.maNguoiDung;

    if (phien.laQuanTriVien) {
      DieuHuongQuanTri.maQuanTriMacDinh = maNguoiDung;
      if (maNguoiDung != null) {
        DieuHuongNguoiDung.maNguoiDungMacDinh = maNguoiDung;
      }
      manHinhKhoiDau = DieuHuongQuanTri(maNguoiDungHienTai: maNguoiDung);
    } else if (maNguoiDung != null) {
      DieuHuongNguoiDung.maNguoiDungMacDinh = maNguoiDung;
      manHinhKhoiDau = DieuHuongNguoiDung(maNguoiDungHienTai: maNguoiDung);
    }
  }

  runApp(MyApp(manHinhKhoiDau: manHinhKhoiDau));
}

class MyApp extends StatelessWidget {
  final Widget manHinhKhoiDau;

  const MyApp({
    super.key,
    this.manHinhKhoiDau = const ManHinhDangNhap(),
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: manHinhKhoiDau,
    );
  }
}