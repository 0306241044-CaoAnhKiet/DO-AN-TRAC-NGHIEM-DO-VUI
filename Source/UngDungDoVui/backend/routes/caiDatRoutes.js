
const express = require('express');
const router = express.Router();

const controller = require('../controllers/caiDatController');

// Lấy cài đặt theo mã người dùng
router.get('/:maNguoiDung', controller.getCaiDat);

// Cập nhật giao diện theo mã người dùng
router.put('/:maNguoiDung', controller.updateGiaoDien);

module.exports = router;
