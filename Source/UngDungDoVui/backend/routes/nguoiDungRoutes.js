
const express = require('express');
const router = express.Router();

const authMiddleware = require('../middlewares/authMiddleware');
const NguoiDungController = require('../controllers/nguoiDungController');

// Lấy thông tin người dùng đang đăng nhập
router.get('/thong-tin', authMiddleware, NguoiDungController.layThongTin);

module.exports = router;
