
const express = require('express');
const router = express.Router();

const authMiddleware = require('../middlewares/authMiddleware');
const DiemDanhController = require('../controllers/diemDanhController');

// Điểm danh
router.post('/', authMiddleware, DiemDanhController.diemDanh);

module.exports = router;
