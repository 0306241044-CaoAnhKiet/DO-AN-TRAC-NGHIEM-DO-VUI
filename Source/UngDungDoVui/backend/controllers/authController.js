const AuthService = require('../services/authService');

class AuthController {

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