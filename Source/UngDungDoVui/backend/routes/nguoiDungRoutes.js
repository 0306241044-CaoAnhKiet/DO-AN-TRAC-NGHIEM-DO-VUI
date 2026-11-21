
const express = require('express');
const router = express.Router();


const authMiddleware = require('../middlewares/authMiddleware');
const NguoiDungController = require('../controllers/nguoiDungController');

// Lấy thông tin người dùng đang đăng nhập
router.get('/thong-tin', authMiddleware, NguoiDungController.layThongTin);

const NguoiDungController = require('../controllers/nguoiDungController');

// Lấy thông tin hồ sơ người dùng
router.get('/ho-so/:maNguoiDung', NguoiDungController.layThongTinHoSo);

// Cập nhật tên hiển thị và số điện thoại
router.put('/ho-so/:maNguoiDung', NguoiDungController.capNhatThongTinHoSo);


module.exports = router;
