const express = require('express');
const router = express.Router();

const AuthController = require('../controllers/authController');

// Đăng ký
router.post('/dang-ky', AuthController.dangKy);

// Đăng nhập
router.post('/dang-nhap', AuthController.dangNhap);

// Đăng xuất
router.post('/dang-xuat', AuthController.dangXuat);

// Quên mật khẩu: kiểm tra số điện thoại
router.post('/quen-mat-khau/kiem-tra-sdt', AuthController.kiemTraSoDienThoai);

// Quên mật khẩu: xác minh OTP và đổi mật khẩu
router.post('/quen-mat-khau/doi-mat-khau', AuthController.doiMatKhau);

// Đổi mật khẩu trong hồ sơ
router.put('/doi-mat-khau', AuthController.doiMatKhauHoSo);

module.exports = router;