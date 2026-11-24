
const LichSuTraLoiModel = require('../models/lichSuTraLoiModel');

class LichSuTraLoiController {

    // LẤY LỊCH SỬ BÀI LÀM
    static async layLichSuBaiLam(req, res) {
        try {
            const maNguoiDung = Number(req.nguoiDung.id);

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return res.status(401).json({
                    success: false,
                    message: 'Thông tin người dùng không hợp lệ!'
                });
            }

            const danhSach = await LichSuTraLoiModel.layLichSuBaiLam(
                maNguoiDung
            );

            return res.status(200).json({
                success: true,
                message: 'Lấy lịch sử bài làm thành công!',
                data: danhSach
            });

        } catch (error) {
            console.error('Lỗi lấy lịch sử bài làm:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể tải lịch sử bài làm!'
            });
        }
    }
}

module.exports = LichSuTraLoiController;
