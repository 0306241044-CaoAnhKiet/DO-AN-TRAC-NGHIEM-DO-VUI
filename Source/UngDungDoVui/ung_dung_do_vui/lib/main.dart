import 'package:flutter/material.dart';
import 'views/nguoi_dung/dieu_huong_nguoi_dung.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DieuHuongNguoiDung(),
    );
  }
}