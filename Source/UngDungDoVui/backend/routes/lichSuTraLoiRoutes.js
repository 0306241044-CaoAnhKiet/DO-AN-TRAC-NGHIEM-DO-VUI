const express = require('express');
const router = express.Router();

const authMiddleware = require('../middlewares/authMiddleware');
const LichSuTraLoiController = require('../controllers/lichSuTraLoiController');

// Lấy lịch sử bài làm của tài khoản đang đăng nhập
router.get('/', authMiddleware, LichSuTraLoiController.layLichSuBaiLam);

module.exports = router;