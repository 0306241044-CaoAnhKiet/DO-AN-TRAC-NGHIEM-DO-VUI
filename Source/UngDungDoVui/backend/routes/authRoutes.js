
const express = require('express');
const router = express.Router();

const AuthController = require('../controllers/authController');

// Đăng ký
router.post('/dang-ky', AuthController.dangKy);

// Đăng nhập
router.post('/dang-nhap', AuthController.dangNhap);

module.exports = router;
