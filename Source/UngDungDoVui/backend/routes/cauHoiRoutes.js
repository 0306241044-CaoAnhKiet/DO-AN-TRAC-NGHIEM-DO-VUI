
const express = require('express');
const router = express.Router();

const controller = require('../controllers/cauHoiController');

// Lấy câu hỏi theo chủ đề
router.get('/chu-de/:maChuDe', controller.layCauHoiTheoChuDe);

// Lấy danh sách câu hỏi
router.get('/', (req, res) => controller.getAll(req, res));

// Thêm câu hỏi
router.post('/', (req, res) => controller.insert(req, res));

// Cập nhật câu hỏi
router.put('/:id', (req, res) => controller.update(req, res));

// Xóa câu hỏi
router.delete('/:id', (req, res) => controller.delete(req, res));

module.exports = router;
