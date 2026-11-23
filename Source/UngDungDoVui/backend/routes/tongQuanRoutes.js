
const express = require('express');
const router = express.Router();

const controller = require('../controllers/tongQuanController');

// GET /api/tong-quan
router.get('/', controller.getTongQuan);

module.exports = router;
