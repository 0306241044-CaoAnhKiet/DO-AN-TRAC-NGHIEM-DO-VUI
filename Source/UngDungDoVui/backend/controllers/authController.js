
const AuthService = require('../services/authService');

class AuthController {

    // API ĐĂNG KÝ
    static async dangKy(req, res) {
        try {
            const { tenTaiKhoan, sdt, matKhau } = req.body;

            if (!tenTaiKhoan || !sdt || !matKhau) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập đầy đủ thông tin!'
                });
            }

            if (tenTaiKhoan.trim().length > 50) {
                return res.status(400).json({
                    success: false,
                    message: 'Tên tài khoản tối đa 50 ký tự!'
                });
            }

            if (sdt.trim().length > 15) {
                return res.status(400).json({
                    success: false,
                    message: 'Số điện thoại tối đa 15 ký tự!'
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
            return res.status(400).json({
                success: false,
                message: error.message
            });
        }
    }

    // API ĐĂNG NHẬP
    static async dangNhap(req, res) {
        try {
            const { tenTaiKhoan, matKhau } = req.body;

            if (!tenTaiKhoan || !matKhau) {
                return res.status(400).json({
                    success: false,
                    message: 'Vui lòng nhập đầy đủ tài khoản và mật khẩu!'
                });
            }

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
            return res.status(401).json({
                success: false,
                message: error.message
            });
        }
    }
}

module.exports = AuthController;
