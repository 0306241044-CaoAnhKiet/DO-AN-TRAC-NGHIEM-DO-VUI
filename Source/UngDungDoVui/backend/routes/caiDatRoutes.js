
const express = require('express');
const router = express.Router();

const controller = require('../controllers/caiDatController');

// Lấy cài đặt
router.get('/', controller.getCaiDat);

// Cập nhật giao diện
router.put('/giao-dien', controller.updateGiaoDien);

// Lấy giao diện theo mã người dùng
router.get('/:maNguoiDung', controller.layGiaoDien);

// Cập nhật giao diện theo mã người dùng
router.put('/:maNguoiDung', controller.capNhatGiaoDien);

module.exports = router;
