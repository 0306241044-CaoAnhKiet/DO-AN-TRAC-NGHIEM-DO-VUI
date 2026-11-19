const express = require('express');
const router = express.Router();

const AuthController = require('../controllers/authController');

// POST: /api/auth/dang-nhap
router.post('/dang-nhap', AuthController.dangNhap);

module.exports = router;