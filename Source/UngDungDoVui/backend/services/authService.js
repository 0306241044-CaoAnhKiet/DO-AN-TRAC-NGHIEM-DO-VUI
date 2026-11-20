
const bcrypt = require('bcryptjs');
const NguoiDungModel = require('../models/nguoiDungModel');
const generateToken = require('../untils/generateToken');

class AuthService {

    // ĐĂNG KÝ
    static async dangKy(tenTaiKhoan, soDienThoai, matKhau) {
        // Kiểm tra tài khoản và số điện thoại trùng
        const daTonTai = await NguoiDungModel.kiemTraTrung(
            tenTaiKhoan,
            soDienThoai
        );

        if (daTonTai) {
            throw new Error('Tên tài khoản hoặc số điện thoại đã tồn tại!');
        }

        // Mã hóa mật khẩu
        const matKhauMaHoa = await bcrypt.hash(matKhau, 10);

        // Lưu vào SQL
        const maNguoiDung = await NguoiDungModel.taoNguoiDung(
            tenTaiKhoan,
            matKhauMaHoa,
            soDienThoai
        );

        return { maNguoiDung };
    }

    // ĐĂNG NHẬP
    static async dangNhap(tenTaiKhoan, matKhau) {
        const nguoiDung = await NguoiDungModel.timNguoiDung(tenTaiKhoan);

        if (!nguoiDung) {
            throw new Error('Tài khoản không tồn tại!');
        }

        let hopLe = false;
        const laMatKhauMaHoa = /^\$2[aby]\$/.test(nguoiDung.MatKhau);

        if (laMatKhauMaHoa) {
            hopLe = await bcrypt.compare(matKhau, nguoiDung.MatKhau);
        } else {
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

        const token = generateToken(nguoiDung);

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
