const service = require('../services/capBacService');

function loi(res, error) {
  const message = error.originalError?.info?.message || error.message || 'Có lỗi xảy ra.';
  const number = error.number || error.originalError?.info?.number;
  const status = (number >= 50001 && number <= 50006) || /không hợp lệ|không được để trống|phải là số nguyên/i.test(message) ? 400 : 500;
  return res.status(status).json({ success: false, message });
}

function validateRank(body) {
  const tenCapBac = String(body.TenCapBac ?? body.tenCapBac ?? '').trim();
  const diemYeuCau = Number(body.DiemYeuCau ?? body.diemYeuCau);
  const iconKey = String(body.IconKey ?? body.iconKey ?? '').trim();
  if (!tenCapBac || tenCapBac.length > 50) throw new Error('Tên cấp bậc không được để trống và tối đa 50 ký tự.');
  if (!Number.isInteger(diemYeuCau) || diemYeuCau < 0) throw new Error('Điểm yêu cầu phải là số nguyên không âm.');
  if (!iconKey || iconKey.length > 100) throw new Error('IconKey không hợp lệ.');
  return { tenCapBac, diemYeuCau, iconKey };
}

exports.getAll = async (req, res) => {
  try { res.json({ success: true, data: await service.layDanhSachCapBac() }); }
  catch (e) { loi(res, e); }
};
exports.create = async (req, res) => {
  try { res.status(201).json({ success: true, data: await service.themCapBac(validateRank(req.body)) }); }
  catch (e) { loi(res, e); }
};
exports.update = async (req, res) => {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id) || id <= 0) throw new Error('Mã cấp bậc không hợp lệ.');
    res.json({ success: true, data: await service.suaCapBac(id, validateRank(req.body)) });
  } catch (e) { loi(res, e); }
};
exports.remove = async (req, res) => {
  try {
    const id = Number(req.params.id);
    if (!Number.isInteger(id) || id <= 0) throw new Error('Mã cấp bậc không hợp lệ.');
    await service.xoaCapBac(id);
    res.json({ success: true, message: 'Xóa cấp bậc thành công.' });
  } catch (e) { loi(res, e); }
};
exports.getUsers = async (req, res) => {
  try { res.json({ success: true, data: await service.layDanhSachNguoiDung() }); }
  catch (e) { loi(res, e); }
};
exports.updateUserPoints = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const diemSo = Number(req.body.DiemSo ?? req.body.diemSo);
    if (!Number.isInteger(id) || id <= 0) throw new Error('Mã người dùng không hợp lệ.');
    if (!Number.isInteger(diemSo) || diemSo < 0) throw new Error('Điểm phải là số nguyên không âm.');
    res.json({ success: true, data: await service.capNhatDiemNguoiDung(id, diemSo) });
  } catch (e) { loi(res, e); }
};
exports.resetSeason = async (req, res) => {
  try {
    const count = await service.resetMuaMoi();
    res.json({ success: true, data: { soNguoiDungDaReset: count }, message: 'Đã reset điểm mùa mới. Lịch sử làm bài được giữ nguyên.' });
  } catch (e) { loi(res, e); }
};
