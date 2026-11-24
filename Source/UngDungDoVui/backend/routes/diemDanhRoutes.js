
const express = require('express');
const router = express.Router();

const authMiddleware = require('../middlewares/authMiddleware');
const DiemDanhController = require('../controllers/diemDanhController');

// Điểm danh
router.post('/', authMiddleware, DiemDanhController.diemDanh);

// Lấy thông tin chuỗi điểm danh
router.get('/thong-tin', authMiddleware, DiemDanhController.layThongTinDiemDanh);

module.exports = router;
