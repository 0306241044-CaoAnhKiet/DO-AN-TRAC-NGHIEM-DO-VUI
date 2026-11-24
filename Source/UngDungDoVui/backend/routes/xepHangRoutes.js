const express = require('express');
const router = express.Router();
const xepHangController = require('../controllers/xepHangController');

router.get('/danh-muc', xepHangController.layDanhMuc);
router.get('/', xepHangController.layBangXepHang);

module.exports = router;