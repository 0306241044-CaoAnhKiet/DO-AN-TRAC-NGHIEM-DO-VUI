
const express = require('express');
const router = express.Router();

const authMiddleware = require('../middlewares/authMiddleware');
const nguoiDungController = require('../controllers/nguoiDungController');

// QUẢN LÝ NGƯỜI DÙNG 

// Thống kê
router.get('/thong-ke', nguoiDungController.getThongKe);

// Danh sách, tìm kiếm, lọc và phân trang
router.get('/', nguoiDungController.getDanhSach);

// Khóa tài khoản
router.put('/:id/khoa', nguoiDungController.khoaTaiKhoan);

// Mở khóa tài khoản
router.put('/:id/mo-khoa', nguoiDungController.moKhoaTaiKhoan);

// Xóa mềm tài khoản
router.delete('/:id', nguoiDungController.xoaTaiKhoan);


// ==================== THÔNG TIN NGƯỜI DÙNG ====================

// Lấy thông tin người dùng đang đăng nhập
router.get(
    '/thong-tin',
    authMiddleware,
    nguoiDungController.layThongTin
);

// Lấy thông tin hồ sơ người dùng
router.get(
    '/ho-so/:maNguoiDung',
    nguoiDungController.layThongTinHoSo
);

// Cập nhật tên hiển thị và số điện thoại
router.put(
    '/ho-so/:maNguoiDung',
    nguoiDungController.capNhatThongTinHoSo
);

// Đổi mật khẩu
router.put(
    '/doi-mat-khau/:maNguoiDung',
    authMiddleware,
    nguoiDungController.doiMatKhau
);

module.exports = router;
