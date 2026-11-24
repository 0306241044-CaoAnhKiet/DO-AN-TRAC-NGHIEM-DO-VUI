const xepHangService = require('../services/xepHangService');

async function layDanhMuc(req, res) {
  try {
    const data = await xepHangService.layDanhMuc();
    res.json({ success: true, data });
  } catch (err) {
    console.error('Lỗi lấy danh mục xếp hạng:', err);
    res.status(500).json({ success: false, message: 'Lỗi máy chủ' });
  }
}

async function layBangXepHang(req, res) {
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
}

module.exports = { layDanhMuc, layBangXepHang };