const express = require('express');
const cors = require('cors');
const xepHangService = require('./services/xepHangService');

const app = express();

app.use(cors({ origin: '*' }));
app.use(express.json());

// API lấy danh sách chủ đề từ bảng ChuDe
app.get('/api/xep-hang/danh-muc', async (req, res) => {
  try {
    const data = await xepHangService.layDanhMuc();
    res.json({ success: true, data });
  } catch (err) {
    console.error('Lỗi lấy danh mục xếp hạng:', err);
    res.status(500).json({ success: false, message: 'Lỗi máy chủ' });
  }
});

// API lấy dữ liệu Bảng Xếp Hạng theo mã chủ đề (?maChuDe=1...)
app.get('/api/xep-hang', async (req, res) => {
  try {
    const maChuDe = parseInt(req.query.maChuDe, 10);
    if (!maChuDe) {
      return res.status(400).json({ success: false, message: 'Thiếu mã chủ đề' });
    }
    const data = await xepHangService.layBangXepHang(maChuDe);
    res.json({ success: true, data });
  } catch (err) {
    console.error('Lỗi lấy bảng xếp hạng:', err);
    res.status(500).json({ success: false, message: 'Lỗi máy chủ' });
  }
});

module.exports = app;