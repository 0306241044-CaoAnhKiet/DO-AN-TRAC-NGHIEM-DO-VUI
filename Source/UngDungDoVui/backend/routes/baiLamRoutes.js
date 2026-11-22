const express = require('express');
const router = express.Router();
const baiLamController = require('../controllers/baiLamController');

router.post('/nop-bai', baiLamController.nopBai);
router.get('/xem-lai/:maBaiLam', baiLamController.xemLaiKetQua);

module.exports = router;