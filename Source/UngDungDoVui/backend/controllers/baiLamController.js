
const baiLamModel = require('../models/baiLamModel');

// Nộp bài và cập nhật điểm
async function nopBai(req, res) {
  try {
    const maTuBody = parseInt(req.body.maNguoiDung, 10);
    const maTuPhien = parseInt(req.app.locals.currentMaNguoiDung, 10);

    const maNguoiDung =
      !Number.isNaN(maTuBody) && maTuBody > 0
        ? maTuBody
        : !Number.isNaN(maTuPhien) && maTuPhien > 0
          ? maTuPhien
          : null;

    const maChuDe = parseInt(req.body.maChuDe, 10);
    const diemThayDoi = parseInt(req.body.diemThayDoi, 10) || 0;
    const soCauDung = parseInt(req.body.soCauDung, 10) || 0;
    const soCauSai = parseInt(req.body.soCauSai, 10) || 0;
    const soCauChuaLam = parseInt(req.body.soCauChuaLam, 10) || 0;

    const thoiGianBatDau = req.body.thoiGianBatDau || null;
    const thoiGianKetThuc = req.body.thoiGianKetThuc || null;
    const chiTiet = Array.isArray(req.body.chiTiet)
      ? req.body.chiTiet
      : [];

    if (!maNguoiDung) {
      return res.status(401).json({
        message: 'Không xác định được người dùng. Vui lòng đăng nhập lại.',
      });
    }

    if (Number.isNaN(maChuDe) || maChuDe <= 0) {
      return res.status(400).json({
        message: 'Mã chủ đề không hợp lệ.',
      });
    }

    console.log('📥 Nhận nộp bài:', {
      maNguoiDung,
      maChuDe,
      diemThayDoi,
      soCauDung,
      soCauSai,
      soCauChuaLam,
      soLuongChiTiet: chiTiet.length,
    });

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

    // Thông báo cho các thiết bị đang xem bảng xếp hạng.
    const io = req.app.get('io');

    if (io) {
      io.emit('leaderboard_updated', {
        maChuDe,
      });
    }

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

// Xem lại chi tiết bài làm
async function xemLaiKetQua(req, res) {
  try {
    const maBaiLam = parseInt(req.params.maBaiLam, 10);

    if (Number.isNaN(maBaiLam) || maBaiLam <= 0) {
      return res.status(400).json({
        message: 'Mã bài làm không hợp lệ.',
      });
    }

    const duLieu = await baiLamModel.layChiTietXemLai(maBaiLam);

    if (!duLieu) {
      return res.status(404).json({
        message: 'Không tìm thấy bài làm.',
      });
    }

    const { baiLam, rows } = duLieu;
    const cauHoiMap = new Map();

    for (const row of rows) {
      if (!cauHoiMap.has(row.MaCauHoi)) {
        cauHoiMap.set(row.MaCauHoi, {
          thuTuCau: row.ThuTuCau,
          maCauHoi: row.MaCauHoi,
          maChuDe: row.MaChuDe,
          tenChuDe: row.TenChuDe,
          noiDungCauHoi: row.NoiDungCauHoi,
          maDapAnDaChon: row.MaDapAnDaChon ?? null,
          maDapAnDung: null,
          trangThaiDungSai: Boolean(row.TrangThaiDungSai),
          danhSachDapAn: [],
        });
      }

      const itemCauHoi = cauHoiMap.get(row.MaCauHoi);
      const laDapAnDung = Boolean(row.LaDapAnDung);

      if (laDapAnDung) {
        itemCauHoi.maDapAnDung = row.MaDapAn;
      }

      itemCauHoi.danhSachDapAn.push({
        maDapAn: row.MaDapAn,
        noiDungDapAn: row.NoiDungDapAn,
        laDapAnDung,
      });
    }

    const danhSachCauHoi = Array.from(cauHoiMap.values());

    const tongSoCau =
      danhSachCauHoi.length > 0
        ? danhSachCauHoi.length
        : baiLam.SoCauDung + baiLam.SoCauSai;

    return res.status(200).json({
      message: 'Lấy chi tiết xem lại kết quả thành công!',
      data: {
        maBaiLam: baiLam.MaBaiLam,
        tenChuDe: baiLam.TenChuDe,
        tongDiem: baiLam.TongDiem,
        soCauDung: baiLam.SoCauDung,
        soCauSai: baiLam.SoCauSai,
        tongSoCau,
        thoiGianLamGiay: Math.max(1, baiLam.ThoiGianLamGiay || 0),
        danhSachCauHoi,
      },
    });
  } catch (error) {
    console.error('❌ Lỗi xem lại kết quả:', error);

    return res.status(500).json({
      message: 'Lỗi máy chủ khi tải chi tiết bài làm.',
    });
  }
}

// Lưu ghi chú bài làm
async function luuGhiChu(req, res) {
  try {
    const maBaiLam = parseInt(req.body.maBaiLam, 10);

    const maTuBody = parseInt(req.body.maNguoiDung, 10);
    const maTuPhien = parseInt(req.app.locals.currentMaNguoiDung, 10);

    const maNguoiDung =
      !Number.isNaN(maTuBody) && maTuBody > 0
        ? maTuBody
        : !Number.isNaN(maTuPhien) && maTuPhien > 0
          ? maTuPhien
          : null;

    const noiDungGhiChu =
      typeof req.body.noiDungGhiChu === 'string'
        ? req.body.noiDungGhiChu.trim()
        : '';

    if (!maNguoiDung) {
      return res.status(401).json({
        message: 'Không xác định được người dùng.',
      });
    }

    if (Number.isNaN(maBaiLam) || maBaiLam <= 0) {
      return res.status(400).json({
        message: 'Mã bài làm không hợp lệ.',
      });
    }

    if (!noiDungGhiChu) {
      return res.status(400).json({
        message: 'Vui lòng nhập nội dung ghi chú.',
      });
    }

    const maGhiChu = await baiLamModel.luuGhiChu({
      maBaiLam,
      maNguoiDung,
      noiDungGhiChu,
    });

    return res.status(201).json({
      message: 'Gửi đánh giá thành công!',
      data: { maGhiChu },
    });
  } catch (error) {
    console.error('Lỗi lưu ghi chú:', error);

    return res.status(500).json({
      message: 'Không thể lưu ghi chú.',
    });
  }
}

// Lấy ghi chú theo mã bài làm
async function layGhiChu(req, res) {
  try {
    const maBaiLam = parseInt(req.params.maBaiLam, 10);

    if (Number.isNaN(maBaiLam) || maBaiLam <= 0) {
      return res.status(400).json({
        message: 'Mã bài làm không hợp lệ.',
      });
    }

    const ghiChu = await baiLamModel.layGhiChu(maBaiLam);

    return res.status(200).json({
      message: 'Lấy ghi chú thành công!',
      data: ghiChu,
    });
  } catch (error) {
    console.error('Lỗi lấy ghi chú:', error);

    return res.status(500).json({
      message: 'Không thể lấy ghi chú.',
    });
  }
}

module.exports = {
  nopBai,
  xemLaiKetQua,
  luuGhiChu,
  layGhiChu,
};
