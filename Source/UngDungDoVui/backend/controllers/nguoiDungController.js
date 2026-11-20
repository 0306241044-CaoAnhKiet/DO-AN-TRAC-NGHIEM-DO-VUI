
const NguoiDungModel = require('../models/nguoiDungModel');

class NguoiDungController {

    // Lấy thông tin người dùng đang đăng nhập
    static async layThongTin(req, res) {
        try {
            const maNguoiDung = req.nguoiDung.id;

            const nguoiDung = await NguoiDungModel.layThongTin(
                maNguoiDung
            );

            if (!nguoiDung) {
                return res.status(404).json({
                    success: false,
                    message: 'Không tìm thấy thông tin người dùng!'
                });
            }

            return res.status(200).json({
                success: true,
                message: 'Lấy thông tin thành công!',
                data: nguoiDung
            });

        } catch (error) {
            console.error('Lỗi lấy thông tin người dùng:', error);

            return res.status(500).json({
                success: false,
                message: 'Lỗi máy chủ!'
            });
        }
    }
}

module.exports = NguoiDungController;
