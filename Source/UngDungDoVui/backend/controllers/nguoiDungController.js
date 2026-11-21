const NguoiDungModel = require('../models/nguoiDungModel');

class NguoiDungController {

    // LẤY THÔNG TIN HỒ SƠ
    static async layThongTinHoSo(req, res) {
        try {
            const maNguoiDung = Number(req.params.maNguoiDung);

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã người dùng không hợp lệ!'
                });
            }

            const nguoiDung = await NguoiDungModel.layThongTinHoSo(maNguoiDung);

            if (!nguoiDung) {
                return res.status(404).json({
                    success: false,
                    message: 'Không tìm thấy thông tin người dùng!'
                });
            }

            return res.status(200).json({
                success: true,
                message: 'Lấy thông tin hồ sơ thành công!',
                data: nguoiDung
            });

        } catch (error) {
            console.error('Lỗi lấy thông tin hồ sơ:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể lấy thông tin hồ sơ!'
            });
        }
    }
}

module.exports = NguoiDungController;