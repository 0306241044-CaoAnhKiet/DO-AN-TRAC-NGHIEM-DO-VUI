const express = require('express');
const router = express.Router();

const {
  layGiaoDien,
  capNhatGiaoDien,
} = require('../controllers/caiDatController');

router.get('/:maNguoiDung', layGiaoDien);
router.put('/:maNguoiDung', capNhatGiaoDien);

module.exports = router;