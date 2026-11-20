
const bcrypt = require('bcryptjs');
const NguoiDungModel = require('../models/nguoiDungModel');
const generateToken = require('../untils/generateToken');
const admin = require('../config/firebaseAdmin');

// Chuẩn hóa số điện thoại Việt Nam
function chuanHoaSDT(sdt) {
    let so = String(sdt || '').replace(/\D/g, '');

    if (so.startsWith('84')) {
        so = '0' + so.substring(2);
    }

    return so;
}

class AuthService {

    // ĐĂNG KÝ
    static async dangKy(tenTaiKhoan, soDienThoai, matKhau) {
        const daTonTai = await NguoiDungModel.kiemTraTrung(
            tenTaiKhoan,
            soDienThoai
        );

        if (daTonTai) {
            throw new Error('Tên tài khoản hoặc số điện thoại đã tồn tại!');
        }

        const matKhauMaHoa = await bcrypt.hash(matKhau, 10);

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
                maCapBac: nguoiDung.MaCapBac,
                tenCapBac: nguoiDung.TenCapBac
            }
        };
    }

    // KIỂM TRA SỐ ĐIỆN THOẠI
    static async kiemTraSoDienThoai(sdt) {
        const soDienThoai = chuanHoaSDT(sdt);

        if (!/^0\d{9,10}$/.test(soDienThoai)) {
            throw new Error('Số điện thoại không hợp lệ!');
        }

        const nguoiDung = await NguoiDungModel.timNguoiDungTheoSDT(
            soDienThoai
        );

        return !!nguoiDung;
    }

    // ĐỔI MẬT KHẨU SAU KHI XÁC MINH FIREBASE
    static async doiMatKhau(firebaseToken, matKhauMoi) {
        if (!firebaseToken) {
            throw new Error('Thiếu mã xác thực Firebase!');
        }

        if (!matKhauMoi || matKhauMoi.length < 6) {
            throw new Error('Mật khẩu phải có ít nhất 6 ký tự!');
        }

        // Xác minh Firebase ID Token
        const decodedToken = await admin.auth().verifyIdToken(firebaseToken);

        if (!decodedToken.phone_number) {
            throw new Error('Số điện thoại Firebase chưa được xác minh!');
        }

        const soDienThoai = chuanHoaSDT(decodedToken.phone_number);

        // Tìm tài khoản trong SQL Server
        const nguoiDung = await NguoiDungModel.timNguoiDungTheoSDT(
            soDienThoai
        );

        if (!nguoiDung) {
            throw new Error('Không tìm thấy tài khoản hợp lệ!');
        }

        // Mã hóa mật khẩu mới
        const matKhauMaHoa = await bcrypt.hash(matKhauMoi, 10);

        // Cập nhật SQL Server
        await NguoiDungModel.capNhatMatKhau(
            nguoiDung.MaNguoiDung,
            matKhauMaHoa
        );

        return true;
    }
}

module.exports = AuthService;
