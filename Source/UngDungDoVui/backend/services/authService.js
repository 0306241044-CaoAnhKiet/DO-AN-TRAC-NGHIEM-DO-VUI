const bcrypt = require('bcryptjs');
const NguoiDungModel = require('../models/nguoiDungModel');
const generateToken = require('../untils/generateToken');

class AuthService {

    static async dangNhap(tenTaiKhoan, matKhau) {

        // Tìm tài khoản
        const nguoiDung = await NguoiDungModel.timNguoiDung(tenTaiKhoan);

        if (!nguoiDung) {
            throw new Error('Tài khoản không tồn tại!');
        }

        // Kiểm tra mật khẩu
        let hopLe = false;

        const laMatKhauMaHoa =
            /^\$2[aby]\$/.test(nguoiDung.MatKhau);

        if (laMatKhauMaHoa) {
            hopLe = await bcrypt.compare(
                matKhau,
                nguoiDung.MatKhau
            );
        } else {
            // Hỗ trợ dữ liệu mật khẩu cũ chưa mã hóa
            hopLe = matKhau === nguoiDung.MatKhau;

            if (hopLe) {
                const matKhauMoi = await bcrypt.hash(matKhau, 10);

                await NguoiDungModel.capNhatMatKhau(
                    nguoiDung.MaNguoiDung,
                    matKhauMoi
                );
            }
        }

        if (!hopLe) {
            throw new Error('Mật khẩu không chính xác!');
        }

        // Tạo JWT Token
        const token = generateToken(nguoiDung);

        // Không trả mật khẩu về client
        return {
            token,
            nguoiDung: {
                maNguoiDung: nguoiDung.MaNguoiDung,
                tenTaiKhoan: nguoiDung.TenTaiKhoan,
                tenHienThi: nguoiDung.TenHienThi,
                sdt: nguoiDung.SDT,
                anhDaiDien: nguoiDung.AnhDaiDien,
                quyenTruyCap: nguoiDung.QuyenTruyCap,
                diemSo: nguoiDung.DiemSo,
                maCapBac: nguoiDung.MaCapBac
            }
        };
    }
}

module.exports = AuthService;