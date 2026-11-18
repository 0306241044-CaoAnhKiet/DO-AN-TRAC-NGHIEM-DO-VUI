import 'package:flutter/material.dart';
import 'views/dang_nhap/man_hinh_dang_nhap.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ManHinhDangNhap(),
    );
  }
}