const express = require('express');
const router = express.Router();

const NguoiDungController = require('../controllers/nguoiDungController');

// Lấy thông tin hồ sơ người dùng
router.get('/ho-so/:maNguoiDung', NguoiDungController.layThongTinHoSo);

module.exports = router;