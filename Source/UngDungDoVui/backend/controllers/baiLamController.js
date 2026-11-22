const baiLamModel = require('../models/baiLamModel');

async function nopBai(req, res) {
  try {
    const maTuBody = parseInt(req.body.maNguoiDung, 10);
    const maTuPhien = parseInt(req.app.locals.currentMaNguoiDung, 10);
    const maNguoiDung =
      !Number.isNaN(maTuBody) && maTuBody > 0
        ? maTuBody
        : !Number.isNaN(maTuPhien) && maTuPhien > 0
        ? maTuPhien
        : 1;

    const maChuDe = parseInt(req.body.maChuDe, 10);
    const diemThayDoi = parseInt(req.body.diemThayDoi, 10) || 0;
    const soCauDung = parseInt(req.body.soCauDung, 10) || 0;
    const soCauSai = parseInt(req.body.soCauSai, 10) || 0;
    const soCauChuaLam = parseInt(req.body.soCauChuaLam, 10) || 0;
    const thoiGianBatDau = req.body.thoiGianBatDau || null;
    const thoiGianKetThuc = req.body.thoiGianKetThuc || null;
    const chiTiet = Array.isArray(req.body.chiTiet) ? req.body.chiTiet : [];

    console.log('📥 Nhận nộp bài:', {
      maNguoiDung,
      maChuDe,
      diemThayDoi,
      soCauDung,
      soCauSai,
      soCauChuaLam,
      soLuongChiTiet: chiTiet.length,
    });

    if (Number.isNaN(maChuDe)) {
      return res.status(400).json({ message: 'Mã chủ đề không hợp lệ.' });
    }

    const ketQuaCapNhat = await baiLamModel.capNhatDiemChuDe({
      maNguoiDung,
      maChuDe,
      diemThayDoi,
      soCauDung,
      soCauSai,
      soCauChuaLam,
      thoiGianBatDau,
      thoiGianKetThuc,
      chiTiet,
    });

    return res.status(200).json({
      message: 'Lưu bài làm và đồng bộ điểm thành công!',
      data: ketQuaCapNhat,
    });
  } catch (error) {
    console.error('❌ Lỗi cập nhật điểm chủ đề:', error);
    return res.status(500).json({
      message: 'Lỗi máy chủ khi lưu bài làm và đồng bộ điểm.',
    });
  }
}

module.exports = { nopBai };