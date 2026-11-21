const express = require('express');
const router = express.Router();

const ChuDeController = require('../controllers/chuDeController');

router.get('/', ChuDeController.layDanhSachChuDe);

module.exports = router;