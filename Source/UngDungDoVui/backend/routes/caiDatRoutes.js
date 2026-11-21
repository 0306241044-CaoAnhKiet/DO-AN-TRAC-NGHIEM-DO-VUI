
const express = require('express');
const router = express.Router();

const controller = require('../controllers/caiDatController');

// Lấy cài đặt
router.get('/', controller.getCaiDat);

// Cập nhật giao diện
router.put('/giao-dien', controller.updateGiaoDien);

module.exports = router;
