
const express = require('express');
const router = express.Router();

const chuDeController = require('../controllers/chuDeController');

// GET: Lấy danh sách chủ đề dành cho người dùng
router.get('/', chuDeController.layDanhSachChuDe);

// GET: Lấy chi tiết chủ đề
router.get('/:id', chuDeController.getById);

// POST: Thêm chủ đề
router.post('/', chuDeController.create);

// PUT: Cập nhật chủ đề
router.put('/:id', chuDeController.update);

// DELETE: Xóa chủ đề
router.delete('/:id', chuDeController.remove);

module.exports = router;
