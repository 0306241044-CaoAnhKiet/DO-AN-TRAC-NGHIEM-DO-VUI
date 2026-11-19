const { sql, connectDB } = require('../config/database');

class NguoiDungModel {

    // Tìm người dùng theo tên tài khoản hoặc số điện thoại
    static async timNguoiDung(tenTaiKhoan) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('tenTaiKhoan', sql.VarChar(50), tenTaiKhoan)
            .query(`
                SELECT TOP 1
                    MaNguoiDung,
                    TenTaiKhoan,
                    MatKhau,
                    QuyenTruyCap,
                    SDT,
                    TenHienThi,
                    AnhDaiDien,
                    DiemSo,
                    MaCapBac
                FROM NguoiDung
                WHERE TenTaiKhoan = @tenTaiKhoan
                   OR SDT = @tenTaiKhoan
            `);

        return result.recordset[0];
    }

    // Cập nhật mật khẩu đã mã hóa
    static async capNhatMatKhau(maNguoiDung, matKhauMoi) {
        const pool = await connectDB();

        await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .input('matKhauMoi', sql.VarChar(255), matKhauMoi)
            .query(`
                UPDATE NguoiDung
                SET MatKhau = @matKhauMoi
                WHERE MaNguoiDung = @maNguoiDung
            `);
    }
}

module.exports = NguoiDungModel;