
const NguoiDungModel = require('../models/nguoiDungModel');

class NguoiDungController {

    // LẤY THÔNG TIN NGƯỜI DÙNG ĐANG ĐĂNG NHẬP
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

            const nguoiDung = await NguoiDungModel.layThongTinHoSo(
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

    // CẬP NHẬT TÊN HIỂN THỊ VÀ SỐ ĐIỆN THOẠI
    static async capNhatThongTinHoSo(req, res) {
        try {
            const maNguoiDung = Number(req.params.maNguoiDung);

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã người dùng không hợp lệ!'
                });
            }

            let { tenHienThi, soDienThoai } = req.body;

            tenHienThi = tenHienThi?.trim() || null;
            soDienThoai = soDienThoai?.trim() || null;

            // Cho phép chỉ thay đổi tên hoặc chỉ thay đổi SĐT
            if (!tenHienThi && !soDienThoai) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập tên hiển thị hoặc số điện thoại cần thay đổi!'
                });
            }

            if (tenHienThi && tenHienThi.length > 200) {
                return res.status(400).json({
                    success: false,
                    message: 'Tên hiển thị không được vượt quá 200 ký tự!'
                });
            }

            if (soDienThoai && soDienThoai.length > 15) {
                return res.status(400).json({
                    success: false,
                    message: 'Số điện thoại không được vượt quá 15 ký tự!'
                });
            }

            await NguoiDungModel.capNhatThongTinHoSo(
                maNguoiDung,
                tenHienThi,
                soDienThoai
            );

            return res.status(200).json({
                success: true,
                message: 'Cập nhật thông tin hồ sơ thành công!'
            });

        } catch (error) {
            console.error('Lỗi cập nhật thông tin hồ sơ:', error);

            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.statusCode
                    ? error.message
                    : 'Không thể cập nhật thông tin hồ sơ!'
            });
        }
    }
}

module.exports = NguoiDungController;
