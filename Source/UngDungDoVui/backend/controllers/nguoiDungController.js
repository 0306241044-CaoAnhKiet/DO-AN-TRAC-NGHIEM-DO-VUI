
const NguoiDungModel = require('../models/nguoiDungModel');
const nguoiDungService = require('../services/nguoiDungService');
const AuthService = require('../services/authService');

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

    // LẤY DANH SÁCH TÀI KHOẢN
    static async getDanhSach(req, res) {
        try {
            const { page, limit, search, status } = req.query;

            const trangThai = ['all', 'active', 'locked'].includes(status)
                ? status
                : 'all';

            const data = await nguoiDungService.getDanhSach({
                page,
                limit,
                search,
                status: trangThai
            });

            return res.status(200).json({
                success: true,
                data
            });

        } catch (error) {
            console.error('Lỗi lấy danh sách người dùng:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể tải danh sách tài khoản.'
            });
        }
    }

    // THỐNG KÊ TÀI KHOẢN
    static async getThongKe(req, res) {
        try {
            const data = await nguoiDungService.getThongKe();

            return res.status(200).json({
                success: true,
                data
            });

        } catch (error) {
            console.error('Lỗi thống kê tài khoản:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể lấy thống kê tài khoản.'
            });
        }
    }

    // KHÓA TÀI KHOẢN
    static async khoaTaiKhoan(req, res) {
        try {
            const maNguoiDung = Number(req.params.id);
            const { soNgay } = req.body;

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã người dùng không hợp lệ.'
                });
            }

            // Chỉ chấp nhận 7 ngày, 30 ngày hoặc null (vĩnh viễn).
            if (soNgay !== 7 && soNgay !== 30 && soNgay !== null) {
                return res.status(400).json({
                    success: false,
                    message: 'Thời hạn khóa không hợp lệ.'
                });
            }

            const success = await nguoiDungService.khoaTaiKhoan(
                maNguoiDung,
                soNgay
            );

            if (!success) {
                return res.status(404).json({
                    success: false,
                    message: 'Không tìm thấy tài khoản.'
                });
            }

            return res.status(200).json({
                success: true,
                message: 'Khóa tài khoản thành công.'
            });

        } catch (error) {
            console.error('Lỗi khóa tài khoản:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể khóa tài khoản.'
            });
        }
    }

    // MỞ KHÓA TÀI KHOẢN
    static async moKhoaTaiKhoan(req, res) {
        try {
            const maNguoiDung = Number(req.params.id);

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã người dùng không hợp lệ.'
                });
            }

            const success = await nguoiDungService.moKhoaTaiKhoan(
                maNguoiDung
            );

            if (!success) {
                return res.status(404).json({
                    success: false,
                    message: 'Không tìm thấy tài khoản.'
                });
            }

            return res.status(200).json({
                success: true,
                message: 'Mở khóa tài khoản thành công.'
            });

        } catch (error) {
            console.error('Lỗi mở khóa tài khoản:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể mở khóa tài khoản.'
            });
        }
    }


    // ĐỔI MẬT KHẨU

    // ĐỔI MẬT KHẨU TRONG HỒ SƠ
    static async doiMatKhau(req, res) {
        try {
            const maNguoiDung = Number(req.params.maNguoiDung);
            const maNguoiDungToken = Number(req.nguoiDung.id);

            const { matKhauCu, matKhauMoi } = req.body;

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã người dùng không hợp lệ!'
                });
            }

            // Kiểm tra tài khoản trong URL có trùng tài khoản đăng nhập
            if (maNguoiDung !== maNguoiDungToken) {
                return res.status(403).json({
                    success: false,
                    message: 'Bạn không có quyền đổi mật khẩu tài khoản này!'
                });
            }

            if (!matKhauCu || !matKhauMoi) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập đầy đủ mật khẩu!'
                });
            }

            await AuthService.doiMatKhauHoSo(
                maNguoiDung,
                matKhauCu,
                matKhauMoi
            );

            return res.status(200).json({
                success: true,
                message: 'Đổi mật khẩu thành công!'
            });

        } catch (error) {
            console.error('Lỗi đổi mật khẩu:', error);

            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.message || 'Không thể đổi mật khẩu!'
            });
        }
    }



    // XÓA MỀM TÀI KHOẢN
    static async xoaTaiKhoan(req, res) {
        try {
            const maNguoiDung = Number(req.params.id);

            if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
                return res.status(400).json({
                    success: false,
                    message: 'Mã người dùng không hợp lệ.'
                });
            }

            const success = await nguoiDungService.xoaMemTaiKhoan(
                maNguoiDung
            );

            if (!success) {
                return res.status(404).json({
                    success: false,
                    message: 'Không tìm thấy tài khoản.'
                });
            }

            return res.status(200).json({
                success: true,
                message: 'Xóa tài khoản thành công.'
            });

        } catch (error) {
            console.error('Lỗi xóa tài khoản:', error);

            return res.status(500).json({
                success: false,
                message: 'Không thể xóa tài khoản.'
            });
        }
    }
}

module.exports = NguoiDungController;
