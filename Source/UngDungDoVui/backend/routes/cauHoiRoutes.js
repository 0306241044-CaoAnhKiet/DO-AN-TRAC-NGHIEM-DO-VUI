const express = require('express');
const router = express.Router();
const cauHoiController = require('../controllers/cauHoiController');

router.get('/chu-de/:maChuDe', cauHoiController.layCauHoiTheoChuDe);

module.exports = router;