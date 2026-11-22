
const express = require('express');
const router = express.Router();

const baiLamController = require('../controllers/baiLamController');

// Nộp bài làm
router.post('/nop-bai', baiLamController.nopBai);

// Xem lại chi tiết bài làm theo mã bài làm
router.get('/xem-lai/:maBaiLam', baiLamController.xemLaiKetQua);

module.exports = router;
