
const cauHoiModel = require('../models/cauHoiModel');
const cauHoiService = require('../services/cauHoiService');

// Xáo trộn mảng
function xaoTronMang(mang) {
  const arr = [...mang];

  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }

  return arr;
}

// Chuẩn hóa nội dung câu hỏi để nhận diện câu cùng ý
function layNoiDungGoc(noiDung = '') {
  let text = String(noiDung).trim().toLowerCase();

  const prefixes = [
    'chọn nhận định đúng:',
    'trong kiến thức phổ thông,',
    'phát biểu nào sau đây đúng?',
    'câu hỏi kiểm tra kiến thức:',
  ];

  for (const prefix of prefixes) {
    if (text.startsWith(prefix)) {
      text = text.slice(prefix.length).trim();
      break;
    }
  }

  return text.replace(/\s+/g, ' ');
}

// Chọn câu hỏi không trùng nội dung
function chonCauHoiKhongTrung(danhSachNguon, soLuong = 20) {
  const nhomMap = new Map();

  for (const ch of xaoTronMang(danhSachNguon)) {
    const key = layNoiDungGoc(ch.noiDung);

    if (!nhomMap.has(key)) {
      nhomMap.set(key, []);
    }

    nhomMap.get(key).push(ch);
  }

  const danhSachNhom = xaoTronMang(Array.from(nhomMap.values()));
  const daChon = [];
  const daChonIds = new Set();

  // Vòng 1: mỗi nhóm nội dung lấy tối đa 1 câu
  for (const nhom of danhSachNhom) {
    if (daChon.length >= soLuong) break;

    const cauNgauNhien = nhom[Math.floor(Math.random() * nhom.length)];

    daChon.push(cauNgauNhien);
    daChonIds.add(String(cauNgauNhien.id));
  }

  // Bù thêm câu khác ID nếu chưa đủ số lượng
  if (daChon.length < soLuong) {
    for (const ch of xaoTronMang(danhSachNguon)) {
      if (daChon.length >= soLuong) break;

      if (!daChonIds.has(String(ch.id))) {
        daChon.push(ch);
        daChonIds.add(String(ch.id));
      }
    }
  }

  return xaoTronMang(daChon).map((ch) => ({
    ...ch,
    danhSachDapAn: xaoTronMang(ch.danhSachDapAn || []),
  }));
}

// Chuyển danh sách ID thành Set
function parseIdSet(queryValue) {
  if (!queryValue) return new Set();

  return new Set(
    String(queryValue)
      .split(',')
      .map((s) => s.trim())
      .filter((s) => s.length > 0)
  );
}

class CauHoiController {

  // Lấy câu hỏi theo chủ đề
  async layCauHoiTheoChuDe(req, res) {
    try {
      const maChuDe = parseInt(req.params.maChuDe, 10);

      if (Number.isNaN(maChuDe)) {
        return res.status(400).json({
          success: false,
          message: 'Mã chủ đề không hợp lệ'
        });
      }

      const danhSach = await cauHoiModel.layCauHoiTheoChuDe(maChuDe);

      const excludeSet = parseIdSet(req.query.excludeIds);
      const recentSet = parseIdSet(req.query.recentIds);

      const soLuongCan = Math.min(20, danhSach.length);

      let nguonChon = danhSach.filter(
        (ch) => !excludeSet.has(String(ch.id))
      );

      let resetHistory = false;

      // Nếu đã làm hết ngân hàng câu hỏi thì xoay vòng mới
      if (nguonChon.length < soLuongCan) {
        resetHistory = true;

        const khacTranTruoc = danhSach.filter(
          (ch) => !recentSet.has(String(ch.id))
        );

        nguonChon = khacTranTruoc.length >= soLuongCan
          ? khacTranTruoc
          : danhSach;
      }

      const ketQua = chonCauHoiKhongTrung(
        nguonChon,
        soLuongCan
      );

      return res.json({
        success: true,
        resetHistory,
        data: ketQua,
      });

    } catch (err) {
      console.error('Lỗi lấy câu hỏi theo chủ đề:', err);

      return res.status(500).json({
        success: false,
        message: 'Lỗi máy chủ'
      });
    }
  }

  // Lấy danh sách câu hỏi có phân trang
  async getAll(req, res) {
    try {
      const page = Number(req.query.page) || 1;
      const pageSize = Number(req.query.pageSize) || 20;
      const search = req.query.search || '';

      const maChuDe = req.query.maChuDe
        ? Number(req.query.maChuDe)
        : null;

      const data = await cauHoiService.getAll({
        page,
        pageSize,
        search,
        maChuDe
      });

      return res.json({
        success: true,
        data: data.items,
        pagination: data.pagination
      });

    } catch (error) {
      return res.status(500).json({
        success: false,
        message: error.message
      });
    }
  }

  // Thêm câu hỏi
  async insert(req, res) {
    try {
      const { maChuDe, noiDungCauHoi, dapAn } = req.body;

      if (!maChuDe || !noiDungCauHoi?.trim()) {
        return res.status(400).json({
          success: false,
          message: 'Vui lòng nhập chủ đề và nội dung câu hỏi.'
        });
      }

      if (!Array.isArray(dapAn) || dapAn.length !== 4) {
        return res.status(400).json({
          success: false,
          message: 'Câu hỏi phải có đúng 4 đáp án.'
        });
      }

      if (dapAn.some(x => !x.noiDungDapAn?.trim())) {
        return res.status(400).json({
          success: false,
          message: 'Vui lòng nhập đủ 4 đáp án.'
        });
      }

      if (dapAn.filter(x => x.laDapAnDung === true).length !== 1) {
        return res.status(400).json({
          success: false,
          message: 'Phải chọn đúng 1 đáp án đúng.'
        });
      }

      const id = await cauHoiService.insert(req.body);

      return res.status(201).json({
        success: true,
        message: 'Thêm câu hỏi thành công.',
        data: {
          maCauHoi: id
        }
      });

    } catch (error) {
      return res.status(error.statusCode || 500).json({
        success: false,
        message: error.message || 'Không thể thêm câu hỏi.'
      });
    }
  }

  // Cập nhật câu hỏi
  async update(req, res) {
    try {
      const id = Number(req.params.id);
      const { maChuDe, noiDungCauHoi, dapAn } = req.body;

      if (!Number.isInteger(id) || id <= 0) {
        return res.status(400).json({
          success: false,
          message: 'Mã câu hỏi không hợp lệ.'
        });
      }

      if (!maChuDe || !noiDungCauHoi?.trim()) {
        return res.status(400).json({
          success: false,
          message: 'Vui lòng nhập chủ đề và nội dung câu hỏi.'
        });
      }

      if (
        !Array.isArray(dapAn) ||
        dapAn.length !== 4 ||
        dapAn.some(x => !x.noiDungDapAn?.trim()) ||
        dapAn.filter(x => x.laDapAnDung === true).length !== 1
      ) {
        return res.status(400).json({
          success: false,
          message: 'Cần đủ 4 đáp án và chọn đúng 1 đáp án đúng.'
        });
      }

      await cauHoiService.update(id, req.body);

      return res.json({
        success: true,
        message: 'Cập nhật câu hỏi thành công. Phiên bản cũ được giữ lại cho lịch sử làm bài.'
      });

    } catch (error) {
      return res.status(error.statusCode || 500).json({
        success: false,
        message: error.message || 'Không thể cập nhật câu hỏi.'
      });
    }
  }

  // Xóa câu hỏi
  async delete(req, res) {
    try {
      const id = Number(req.params.id);

      if (!Number.isInteger(id) || id <= 0) {
        return res.status(400).json({
          success: false,
          message: 'Mã câu hỏi không hợp lệ.'
        });
      }

      await cauHoiService.delete(id);

      return res.json({
        success: true,
        message: 'Đã ẩn câu hỏi khỏi ngân hàng đề. Lịch sử làm bài cũ được giữ nguyên.'
      });

    } catch (error) {
      return res.status(error.statusCode || 500).json({
        success: false,
        message: error.message || 'Không thể ẩn câu hỏi.'
      });
    }
  }
}

module.exports = new CauHoiController();
