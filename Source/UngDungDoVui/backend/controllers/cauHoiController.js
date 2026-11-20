const cauHoiModel = require('../models/cauHoiModel');

async function layCauHoiTheoChuDe(req, res) {
  try {
    const maChuDe = parseInt(req.params.maChuDe, 10);
    if (Number.isNaN(maChuDe)) {
      return res.status(400).json({ success: false, message: 'Mã chủ đề không hợp lệ' });
    }

    const danhSach = await cauHoiModel.layCauHoiTheoChuDe(maChuDe);

    for (let i = danhSach.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [danhSach[i], danhSach[j]] = [danhSach[j], danhSach[i]];
    }

    const ketQua = danhSach.slice(0, 20).map((ch) => {
      const dapAn = [...ch.danhSachDapAn];
      for (let i = dapAn.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [dapAn[i], dapAn[j]] = [dapAn[j], dapAn[i]];
      }
      return { ...ch, danhSachDapAn: dapAn };
    });

    res.json({ success: true, data: ketQua });
  } catch (err) {
    console.error('Lỗi lấy câu hỏi theo chủ đề:', err);
    res.status(500).json({ success: false, message: 'Lỗi máy chủ' });
  }
}

module.exports = { layCauHoiTheoChuDe };