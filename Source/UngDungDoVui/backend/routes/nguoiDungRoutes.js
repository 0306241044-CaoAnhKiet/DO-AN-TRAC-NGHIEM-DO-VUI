
const express = require('express');
const router = express.Router();

const nguoiDungController = require('../controllers/nguoiDungController');

// Thống kê
router.get('/thong-ke', nguoiDungController.getThongKe);

// Danh sách, tìm kiếm, lọc và phân trang
router.get('/', nguoiDungController.getDanhSach);

// Khóa tài khoản
router.put('/:id/khoa', nguoiDungController.khoaTaiKhoan);

// Mở khóa tài khoản
router.put('/:id/mo-khoa', nguoiDungController.moKhoaTaiKhoan);

// Xóa mềm
router.delete('/:id', nguoiDungController.xoaTaiKhoan);

module.exports = router;
