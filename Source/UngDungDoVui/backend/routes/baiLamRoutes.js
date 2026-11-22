const express = require('express');
const router = express.Router();
const baiLamController = require('../controllers/baiLamController');

router.post('/nop-bai', baiLamController.nopBai);

module.exports = router;