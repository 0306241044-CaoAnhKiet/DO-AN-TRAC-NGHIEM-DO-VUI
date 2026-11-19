const chuDeModel = require('../models/chuDeModel');

const getDanhSachChuDe = async (req, res) => {
  try {
    const data = await chuDeModel.layTatCaChuDe();
    res.status(200).json({
      success: true,
      data: data,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Lỗi lấy danh sách chủ đề',
      error: error.message,
    });
  }
};

module.exports = { getDanhSachChuDe };