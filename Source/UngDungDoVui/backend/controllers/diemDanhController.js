
const DiemDanhModel = require('../models/diemDanhModel');

class DiemDanhController {

    // Điểm danh người dùng
    static async diemDanh(req, res) {
        try {
            const maNguoiDung = req.nguoiDung.id;

            const ketQua = await DiemDanhModel.diemDanh(maNguoiDung);

            if (ketQua.daDiemDanh) {
                return res.status(400).json({
                    success: false,
                    message: ketQua.message
                });
            }

            return res.status(200).json({
                success: true,
                message: ketQua.message,
                data: {
                    diemNhan: ketQua.diemNhan,
                    chuoiNgay: ketQua.chuoiNgay,
                    ngayTrongChuKy: ketQua.ngayTrongChuKy
                }
            });

        } catch (error) {
            console.error('Lỗi điểm danh:', error);

            return res.status(500).json({
                success: false,
                message: error.message || 'Lỗi máy chủ!'
            });
        }
    }

    // Lấy thông tin điểm danh người dùng
    static async layThongTinDiemDanh(req, res) {
        try {
            const maNguoiDung = req.nguoiDung.id;

            const ketQua =
                await DiemDanhModel.layThongTinDiemDanh(maNguoiDung);

            return res.status(200).json({
                success: true,
                data: ketQua
            });

        } catch (error) {
            console.error('Lỗi lấy thông tin điểm danh:', error);

            return res.status(500).json({
                success: false,
                message: error.message || 'Lỗi máy chủ!'
            });
        }
    }
}

module.exports = DiemDanhController;
