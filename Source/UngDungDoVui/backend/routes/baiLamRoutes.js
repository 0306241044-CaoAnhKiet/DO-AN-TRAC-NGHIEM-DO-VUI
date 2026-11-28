const express = require('express');
const router = express.Router();

const baiLamController = require('../controllers/baiLamController');

// Nộp bài làm
router.post('/nop-bai', baiLamController.nopBai);

// Lưu ghi chú bài làm
router.post('/ghi-chu', baiLamController.luuGhiChu);

// Xem lại chi tiết bài làm theo mã bài làm
router.get('/xem-lai/:maBaiLam', baiLamController.xemLaiKetQua);

// Lấy ghi chú theo mã bài làm
router.get('/ghi-chu/:maBaiLam', baiLamController.layGhiChu);

module.exports = router;