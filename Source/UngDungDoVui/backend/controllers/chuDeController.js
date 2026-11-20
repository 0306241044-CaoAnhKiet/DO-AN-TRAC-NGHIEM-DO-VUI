const chuDeModel = require('../models/chuDeModel');

async function layDanhSachChuDe(req, res) {
  try {
    const data = await chuDeModel.layDanhSachChuDe();
    res.json({ success: true, data });
  } catch (err) {
    console.error('Lỗi lấy danh sách chủ đề:', err);
    res.status(500).json({ success: false, message: 'Lỗi máy chủ' });
  }
}

module.exports = { layDanhSachChuDe };