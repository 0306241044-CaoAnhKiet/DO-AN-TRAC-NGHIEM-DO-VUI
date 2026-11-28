const AuthService = require('../services/authService');

class AuthController {

    // ĐĂNG KÝ
    static async dangKy(req, res) {
        try {
            const { tenTaiKhoan, sdt, matKhau } = req.body;

            if (!tenTaiKhoan || !sdt || !matKhau) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập đầy đủ thông tin!'
                });
            }

            if (tenTaiKhoan.trim().length > 50 || sdt.trim().length > 15) {
                return res.status(400).json({
                    success: false,
                    message: 'Thông tin nhập vào vượt quá giới hạn!'
                });
            }

            const ketQua = await AuthService.dangKy(
                tenTaiKhoan.trim(),
                sdt.trim(),
                matKhau
            );

            return res.status(201).json({
                success: true,
                message: 'Đăng ký thành công!',
                data: ketQua
            });

        } catch (error) {
            return res.status(error.statusCode || 400).json({
                success: false,
                message: error.message
            });
        }
    }

    // ĐĂNG NHẬP
    static async dangNhap(req, res) {
        try {
            const { tenTaiKhoan, matKhau } = req.body;

            const ketQua = await AuthService.dangNhap(
                tenTaiKhoan,
                matKhau
            );

            return res.status(200).json({
                success: true,
                message: 'Đăng nhập thành công!',
                data: ketQua
            });

        } catch (error) {
            // Phân biệt lỗi nghiệp vụ (400/401/403) và lỗi hệ thống/CSDL (500)
            if (error.statusCode) {
                return res.status(error.statusCode).json({
                    success: false,
                    field: error.field || null,
                    message: error.message
                });
            }

            console.error('Lỗi hệ thống khi đăng nhập:', error);
            return res.status(500).json({
                success: false,
                message: 'Lỗi hệ thống hoặc mất kết nối cơ sở dữ liệu. Vui lòng thử lại!'
            });
        }
    }

    // ĐĂNG XUẤT
    static async dangXuat(req, res) {
        try {
            const { maNguoiDung } = req.body;

            if (!maNguoiDung) {
                return res.status(400).json({
                    success: false,
                    message: 'Thiếu mã người dùng!'
                });
            }

            await AuthService.dangXuat(maNguoiDung);

            return res.status(200).json({
                success: true,
                message: 'Đăng xuất thành công!'
            });

        } catch (error) {
            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.statusCode
                    ? error.message
                    : 'Lỗi hệ thống khi đăng xuất!'
            });
        }
    }

    // KIỂM TRA SỐ ĐIỆN THOẠI
    static async kiemTraSoDienThoai(req, res) {
        try {
            const { sdt } = req.body;

            if (!sdt) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập số điện thoại!'
                });
            }

            const tonTai = await AuthService.kiemTraSoDienThoai(sdt);

            if (!tonTai) {
                return res.status(404).json({
                    success: false,
                    message: 'Số điện thoại chưa được đăng ký!'
                });
            }

            return res.status(200).json({
                success: true,
                message: 'Số điện thoại hợp lệ!'
            });

        } catch (error) {
            return res.status(error.statusCode || 400).json({
                success: false,
                message: error.message
            });
        }
    }

    // ĐỔI MẬT KHẨU
    static async doiMatKhau(req, res) {
        try {
            const { matKhauMoi } = req.body;
            const authorization = req.headers.authorization;

            if (!authorization || !authorization.startsWith('Bearer ')) {
                return res.status(401).json({
                    success: false,
                    message: 'Thiếu Firebase ID Token!'
                });
            }

            if (!matKhauMoi || matKhauMoi.length < 6) {
                return res.status(400).json({
                    success: false,
                    message: 'Mật khẩu mới phải có ít nhất 6 ký tự!'
                });
            }

            const firebaseToken = authorization.substring(7);

            await AuthService.doiMatKhau(firebaseToken, matKhauMoi);

            return res.status(200).json({
                success: true,
                message: 'Đổi mật khẩu thành công!'
            });

        } catch (error) {
            console.error('Lỗi đổi mật khẩu:', error);

            return res.status(error.statusCode || 401).json({
                success: false,
                message: 'Xác minh không thành công hoặc không thể đổi mật khẩu!'
            });
        }
    }

    // ĐỔI MẬT KHẨU TRONG HỒ SƠ
    static async doiMatKhauHoSo(req, res) {
        try {
            const { maNguoiDung, matKhauCu, matKhauMoi } = req.body;

            if (!maNguoiDung || !matKhauCu || !matKhauMoi) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập đầy đủ thông tin!'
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
            return res.status(error.statusCode || 500).json({
                success: false,
                message: error.statusCode
                    ? error.message
                    : 'Không thể đổi mật khẩu. Vui lòng thử lại!'
            });
        }
    }
}

module.exports = AuthController;