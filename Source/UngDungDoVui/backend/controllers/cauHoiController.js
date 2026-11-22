const cauHoiModel = require('../models/cauHoiModel');

function xaoTronMang(mang) {
  const arr = [...mang];
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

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

function chonCauHoiKhongTrung(danhSachNguon, soLuong = 20) {
  // Gom nhóm theo nội dung gốc để 1 trận 20 câu không bị lặp 2 câu cùng ý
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

  // Vòng 1: mỗi nhóm nội dung chỉ lấy tối đa 1 câu ngẫu nhiên
  for (const nhom of danhSachNhom) {
    if (daChon.length >= soLuong) break;
    const cauNgauNhien = nhom[Math.floor(Math.random() * nhom.length)];
    daChon.push(cauNgauNhien);
    daChonIds.add(String(cauNgauNhien.id));
  }

  // Nếu chủ đề có ít hơn 20 nhóm nội dung gốc thì bù thêm câu khác ID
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

function parseIdSet(queryValue) {
  if (!queryValue) return new Set();
  return new Set(
    String(queryValue)
      .split(',')
      .map((s) => s.trim())
      .filter((s) => s.length > 0)
  );
}

async function layCauHoiTheoChuDe(req, res) {
  try {
    const maChuDe = parseInt(req.params.maChuDe, 10);
    if (Number.isNaN(maChuDe)) {
      return res.status(400).json({ success: false, message: 'Mã chủ đề không hợp lệ' });
    }

    const danhSach = await cauHoiModel.layCauHoiTheoChuDe(maChuDe);
    const excludeSet = parseIdSet(req.query.excludeIds);
    const recentSet = parseIdSet(req.query.recentIds);
    const soLuongCan = Math.min(20, danhSach.length);

    let nguonChon = danhSach.filter((ch) => !excludeSet.has(String(ch.id)));
    let resetHistory = false;

    // Nếu đã làm hết toàn bộ ngân hàng câu hỏi của chủ đề -> xoay vòng mới (vẫn tránh trùng trận liền trước)
    if (nguonChon.length < soLuongCan) {
      resetHistory = true;
      const khacTranTruoc = danhSach.filter((ch) => !recentSet.has(String(ch.id)));
      nguonChon = khacTranTruoc.length >= soLuongCan ? khacTranTruoc : danhSach;
    }

    const ketQua = chonCauHoiKhongTrung(nguonChon, soLuongCan);

    res.json({
      success: true,
      resetHistory,
      data: ketQua,
    });
  } catch (err) {
    console.error('Lỗi lấy câu hỏi theo chủ đề:', err);
    res.status(500).json({ success: false, message: 'Lỗi máy chủ' });
  }
}

module.exports = { layCauHoiTheoChuDe };