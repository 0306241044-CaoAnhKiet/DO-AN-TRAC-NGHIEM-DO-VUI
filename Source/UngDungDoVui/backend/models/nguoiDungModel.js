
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

    // Kiểm tra tài khoản hoặc số điện thoại đã tồn tại
    static async kiemTraTrung(tenTaiKhoan, sdt) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('tenTaiKhoan', sql.VarChar(50), tenTaiKhoan)
            .input('sdt', sql.VarChar(15), sdt)
            .query(`
                SELECT TOP 1 MaNguoiDung
                FROM NguoiDung
                WHERE TenTaiKhoan = @tenTaiKhoan
                   OR SDT = @sdt
            `);

        return result.recordset.length > 0;
    }

    // Thêm người dùng mới
    static async taoNguoiDung(tenTaiKhoan, matKhau, sdt) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('tenTaiKhoan', sql.VarChar(50), tenTaiKhoan)
            .input('matKhau', sql.VarChar(255), matKhau)
            .input('sdt', sql.VarChar(15), sdt)
            .query(`
                INSERT INTO NguoiDung (
                    TenTaiKhoan,
                    MatKhau,
                    QuyenTruyCap,
                    SDT,
                    TenHienThi,
                    DiemSo,
                    MaCapBac,
                    TrangThai,
                    DaXoa
                )
                OUTPUT INSERTED.MaNguoiDung
                VALUES (
                    @tenTaiKhoan,
                    @matKhau,
                    N'User',
                    @sdt,
                    @tenTaiKhoan,
                    0,
                    1,
                    1,
                    0
                )
            `);

        return result.recordset[0].MaNguoiDung;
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

    // Tìm người dùng theo số điện thoại đang hoạt động
    static async timNguoiDungTheoSDT(sdt) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('sdt', sql.VarChar(15), sdt)
            .query(`
                SELECT TOP 1
                    MaNguoiDung,
                    TenTaiKhoan,
                    SDT,
                    TrangThai,
                    DaXoa
                FROM NguoiDung
                WHERE SDT = @sdt
                  AND TrangThai = 1
                  AND (DaXoa = 0 OR DaXoa IS NULL)
            `);

        return result.recordset[0];
    }
}

module.exports = NguoiDungModel;
