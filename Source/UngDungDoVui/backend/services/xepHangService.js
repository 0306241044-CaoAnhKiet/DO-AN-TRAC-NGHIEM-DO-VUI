const xepHangModel = require('../models/xepHangModel');

async function layDanhMuc() {
  return await xepHangModel.layDanhMuc();
}

async function layBangXepHang(maChuDe) {
  return await xepHangModel.layBangXepHang(maChuDe);
}

module.exports = { layDanhMuc, layBangXepHang };