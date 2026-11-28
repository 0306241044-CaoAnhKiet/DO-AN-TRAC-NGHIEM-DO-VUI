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

// Tạo đối tượng lỗi kèm mã HTTP và trường dữ liệu (nếu có)
function taoLoi(message, statusCode = 400, field = null) {
    const error = new Error(message);
    error.statusCode = statusCode;
    if (field) {
        error.field = field;
    }
    return error;
}

// Định dạng thời gian mở khóa theo giờ Việt Nam
function dinhDangThoiGian(dateValue) {
    const date = new Date(dateValue);
    const gio = String(date.getHours()).padStart(2, '0');
    const phut = String(date.getMinutes()).padStart(2, '0');
    const ngay = String(date.getDate()).padStart(2, '0');
    const thang = String(date.getMonth() + 1).padStart(2, '0');
    const nam = date.getFullYear();
    return `${gio}:${phut} ngày ${ngay}/${thang}/${nam}`;
}

class AuthService {

    // ĐĂNG KÝ
    static async dangKy(tenTaiKhoan, soDienThoai, matKhau) {
        const sdtChuanHoa = chuanHoaSDT(soDienThoai);

        const daTonTai = await NguoiDungModel.kiemTraTrung(
            tenTaiKhoan,
            sdtChuanHoa
        );

        if (daTonTai) {
            throw taoLoi('Tên tài khoản hoặc số điện thoại đã tồn tại!', 400);
        }

        const matKhauMaHoa = await bcrypt.hash(matKhau, 10);

        const maNguoiDung = await NguoiDungModel.taoNguoiDung(
            tenTaiKhoan,
            matKhauMaHoa,
            sdtChuanHoa
        );

        return { maNguoiDung };
    }

    // ĐĂNG NHẬP
    static async dangNhap(tenTaiKhoan, matKhau) {
        const taiKhoanNhap = String(tenTaiKhoan || '').trim();
        const matKhauNhap = String(matKhau || '');

        // 1. Kiểm tra dữ liệu đầu vào (Ngoại lệ 4a)
        if (!taiKhoanNhap) {
            throw taoLoi('Vui lòng nhập tên tài khoản hoặc số điện thoại!', 400, 'tenTaiKhoan');
        }

        if (taiKhoanNhap.length > 50) {
            throw taoLoi('Tên tài khoản hoặc số điện thoại tối đa 50 ký tự!', 400, 'tenTaiKhoan');
        }

        const laSoDienThoai = /^\+?\d+$/.test(taiKhoanNhap);
        let sdtChuanHoa = null;

        if (laSoDienThoai) {
            sdtChuanHoa = chuanHoaSDT(taiKhoanNhap);
            if (!/^0\d{9,10}$/.test(sdtChuanHoa)) {
                throw taoLoi('Số điện thoại không đúng định dạng!', 400, 'tenTaiKhoan');
            }
        } else if (!/^[a-zA-Z0-9_.-]{3,50}$/.test(taiKhoanNhap)) {
            throw taoLoi('Tên tài khoản phải từ 3–50 ký tự và không chứa ký tự đặc biệt!', 400, 'tenTaiKhoan');
        }

        if (!matKhauNhap) {
            throw taoLoi('Vui lòng nhập mật khẩu!', 400, 'matKhau');
        }

        if (matKhauNhap.length < 5 || matKhauNhap.length > 255) {
            throw taoLoi('Mật khẩu phải có từ 5 đến 255 ký tự!', 400, 'matKhau');
        }

        // 2. Tìm tài khoản trên hệ thống
        const nguoiDung = await NguoiDungModel.timNguoiDung(
            taiKhoanNhap,
            sdtChuanHoa
        );

        // Ngoại lệ 4b: Không tìm thấy tài khoản
        if (!nguoiDung) {
            throw taoLoi('Tài khoản hoặc mật khẩu không chính xác!', 401);
        }

        // Ngoại lệ 4c (trường hợp đã bị xóa mềm)
        if (nguoiDung.DaXoa === true || nguoiDung.DaXoa === 1) {
            throw taoLoi('Tài khoản không tồn tại hoặc đã bị vô hiệu hóa!', 403);
        }

        // 3. Xác thực mật khẩu
        let hopLe = false;
        const laMatKhauMaHoa = /^\$2[aby]\$/.test(nguoiDung.MatKhau);

        if (laMatKhauMaHoa) {
            hopLe = await bcrypt.compare(matKhauNhap, nguoiDung.MatKhau);
        } else {
            hopLe = matKhauNhap === nguoiDung.MatKhau;

            if (hopLe) {
                const matKhauMoi = await bcrypt.hash(matKhauNhap, 10);
                await NguoiDungModel.capNhatMatKhau(
                    nguoiDung.MaNguoiDung,
                    matKhauMoi
                );
            }
        }

        // Ngoại lệ 4b: Sai mật khẩu
        if (!hopLe) {
            throw taoLoi('Tài khoản hoặc mật khẩu không chính xác!', 401);
        }

        // 4. Kiểm tra trạng thái khóa tài khoản (Ngoại lệ 4c)
        if (nguoiDung.TrangThai === false || nguoiDung.TrangThai === 0) {
            if (nguoiDung.ThoiGianKhoaDen) {
                const thoiGianKhoaDen = new Date(nguoiDung.ThoiGianKhoaDen);
                const hienTai = new Date();

                if (thoiGianKhoaDen > hienTai) {
                    const thoiGianMoKhoa = dinhDangThoiGian(thoiGianKhoaDen);
                    throw taoLoi(
                        `Tài khoản của bạn đang bị khóa tạm thời đến ${thoiGianMoKhoa}!`,
                        403
                    );
                }

                // Đã hết hạn khóa tạm thời -> tự động mở khóa
                await NguoiDungModel.moKhoaTaiKhoan(nguoiDung.MaNguoiDung);
            } else {
                // TrangThai = 0 và ThoiGianKhoaDen = NULL -> Khóa vĩnh viễn
                throw taoLoi('Tài khoản của bạn đã bị khóa vĩnh viễn!', 403);
            }
        }

        // 4.5. Kiểm tra trạng thái đăng nhập (0 = đang đăng nhập, 1 = chưa đăng nhập)
        if (nguoiDung.TrangThaiDN === false || nguoiDung.TrangThaiDN === 0) {
            throw taoLoi('Tài khoản này đang được đăng nhập trên thiết bị khác!', 403);
        }

        const daChuyenTrangThai = await NguoiDungModel.chuyenTrangThaiDangNhap(
            nguoiDung.MaNguoiDung
        );

        if (!daChuyenTrangThai) {
            throw taoLoi('Tài khoản này đang được đăng nhập trên thiết bị khác!', 403);
        }

        // 5. Tạo token & trả về thông tin người dùng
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

    // ĐĂNG XUẤT (chuyển TrangThaiDN từ 0 về lại 1)
    static async dangXuat(maNguoiDung) {
        if (!maNguoiDung || !Number.isInteger(Number(maNguoiDung))) {
            throw taoLoi('Mã người dùng không hợp lệ!', 400);
        }

        await NguoiDungModel.capNhatTrangThaiDN(Number(maNguoiDung), 1);
        return true;
    }

    // KIỂM TRA SỐ ĐIỆN THOẠI
    static async kiemTraSoDienThoai(sdt) {
        const soDienThoai = chuanHoaSDT(sdt);

        if (!/^0\d{9,10}$/.test(soDienThoai)) {
            throw taoLoi('Số điện thoại không hợp lệ!', 400);
        }

        const nguoiDung = await NguoiDungModel.timNguoiDungTheoSDT(
            soDienThoai
        );

        return !!nguoiDung;
    }

    // ĐỔI MẬT KHẨU SAU KHI XÁC MINH FIREBASE
    static async doiMatKhau(firebaseToken, matKhauMoi) {
        if (!firebaseToken) {
            throw taoLoi('Thiếu mã xác thực Firebase!', 400);
        }

        if (!matKhauMoi || matKhauMoi.length < 6) {
            throw taoLoi('Mật khẩu phải có ít nhất 6 ký tự!', 400);
        }

        const decodedToken = await admin.auth().verifyIdToken(firebaseToken);

        if (!decodedToken.phone_number) {
            throw taoLoi('Số điện thoại Firebase chưa được xác minh!', 400);
        }

        const soDienThoai = chuanHoaSDT(decodedToken.phone_number);

        const nguoiDung = await NguoiDungModel.timNguoiDungTheoSDT(
            soDienThoai
        );

        if (!nguoiDung) {
            throw taoLoi('Không tìm thấy tài khoản hợp lệ!', 404);
        }

        const matKhauMaHoa = await bcrypt.hash(matKhauMoi, 10);

        await NguoiDungModel.capNhatMatKhau(
            nguoiDung.MaNguoiDung,
            matKhauMaHoa
        );

        return true;
    }

    // ĐỔI MẬT KHẨU TRONG HỒ SƠ
    static async doiMatKhauHoSo(maNguoiDung, matKhauCu, matKhauMoi) {
        if (!maNguoiDung || !Number.isInteger(Number(maNguoiDung))) {
            throw taoLoi('Mã người dùng không hợp lệ!', 400);
        }

        if (!matKhauCu || !matKhauMoi) {
            throw taoLoi('Vui lòng nhập đầy đủ thông tin!', 400);
        }

        if (matKhauMoi.length < 6) {
            throw taoLoi('Mật khẩu mới phải có ít nhất 6 ký tự!', 400);
        }

        if (matKhauCu === matKhauMoi) {
            throw taoLoi('Mật khẩu mới không được trùng mật khẩu hiện tại!', 400);
        }

        const nguoiDung = await NguoiDungModel.timNguoiDungTheoMa(
            Number(maNguoiDung)
        );

        if (!nguoiDung || nguoiDung.DaXoa === true || nguoiDung.DaXoa === 1) {
            throw taoLoi('Không tìm thấy tài khoản!', 404);
        }

        if (nguoiDung.TrangThai === false || nguoiDung.TrangThai === 0) {
            throw taoLoi('Tài khoản đang bị khóa!', 403);
        }

        // Kiểm tra mật khẩu hiện tại
        const laMatKhauMaHoa = /^\$2[aby]\$/.test(nguoiDung.MatKhau);

        let matKhauHopLe = false;

        if (laMatKhauMaHoa) {
            matKhauHopLe = await bcrypt.compare(
                matKhauCu,
                nguoiDung.MatKhau
            );
        } else {
            // Hỗ trợ tài khoản cũ chưa mã hóa mật khẩu
            matKhauHopLe = matKhauCu === nguoiDung.MatKhau;
        }

        if (!matKhauHopLe) {
            throw taoLoi('Mật khẩu hiện tại không chính xác!', 400);
        }

        // Mã hóa mật khẩu mới trước khi lưu SQL
        const matKhauMaHoa = await bcrypt.hash(matKhauMoi, 10);

        await NguoiDungModel.capNhatMatKhau(
            nguoiDung.MaNguoiDung,
            matKhauMaHoa
        );

        return true;
    }
}

module.exports = AuthService;