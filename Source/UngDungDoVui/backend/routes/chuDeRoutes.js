const express = require('express');
const router = express.Router();
const chuDeController = require('../controllers/chuDeController');

router.get('/', chuDeController.getDanhSachChuDe);

module.exports = router;