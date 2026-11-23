const ChuDeModel = require('../models/chuDeModel');

class ChuDeController {
    static async layDanhSachChuDe(req, res) {
        try {
            const danhSach = await ChuDeModel.layDanhSachChuDe();

            return res.status(200).json({
                success: true,
                data: danhSach
            });
        } catch (error) {
            console.error('Lỗi lấy danh sách chủ đề:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể lấy danh sách chủ đề!'
            });
        }
    }
}

module.exports = ChuDeController;