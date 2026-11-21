
import 'package:ung_dung_do_vui/models/nguoi_dung.dart';

class ThongTinCaNhanViewModel {
  final NguoiDungModel nguoiDung = NguoiDungModel(
    hoTen: 'Nguyễn Văn A',
    anhDaiDien: '',
    soNgayChuoi: 18,
    capBac: 'Vàng III',
    tongDiem: 12450,
    tyLeDung: 92.5,
    cauDung: 845,
    cauSai: 68,
  );

  String kiemTraMatKhau({
    required String matKhauMoi,
    required String xacNhanMatKhau,
  }) {
    if (matKhauMoi.isEmpty || xacNhanMatKhau.isEmpty) {
      return 'Vui lòng nhập đầy đủ thông tin';
    }

    if (matKhauMoi.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự';
    }

    if (matKhauMoi != xacNhanMatKhau) {
      return 'Mật khẩu xác nhận không khớp';
    }

    return '';
  }
}
