const { sql, connectDB } = require('../config/database');

class NguoiDungModel {

    // Tìm người dùng theo tên tài khoản hoặc số điện thoại (lấy kèm trạng thái khóa/xóa)
    static async timNguoiDung(tenTaiKhoan, sdtChuanHoa = null) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('tenTaiKhoan', sql.VarChar(50), tenTaiKhoan)
            .input('sdt', sql.VarChar(15), sdtChuanHoa || tenTaiKhoan)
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
                    MaCapBac,
                    TrangThai,
                    ThoiGianKhoaDen,
                    DaXoa
                FROM NguoiDung
                WHERE TenTaiKhoan = @tenTaiKhoan
                   OR SDT = @sdt
            `);

        return result.recordset[0];
    }

    // Tự động mở khóa tài khoản khi đã hết thời gian khóa tạm thời
    static async moKhoaTaiKhoan(maNguoiDung) {
        const pool = await connectDB();

        await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .query(`
                UPDATE NguoiDung
                SET TrangThai = 1,
                    ThoiGianKhoaDen = NULL
                WHERE MaNguoiDung = @maNguoiDung
            `);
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


    // Thêm người dùng mới và tạo xếp hạng cho tất cả chủ đề
    static async taoNguoiDung(tenTaiKhoan, matKhau, sdt) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            // 1. Tạo tài khoản người dùng
            const result = await new sql.Request(transaction)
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

            const maNguoiDung = result.recordset[0].MaNguoiDung;

            // 2. Tạo xếp hạng cho tất cả chủ đề
            await new sql.Request(transaction)
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .query(`
                    INSERT INTO XepHangChuDe (
                        MaNguoiDung,
                        MaChuDe,
                        DiemSo,
                        MaCapBac
                    )
                    SELECT
                        @maNguoiDung,
                        MaChuDe,
                        0,
                        1
                    FROM ChuDe
                `);

            // 3. Hoàn tất giao dịch
            await transaction.commit();

            return maNguoiDung;

        } catch (error) {
            await transaction.rollback();
            throw error;
        }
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

    // Lấy thông tin người dùng từ SQL Server
    static async layThongTin(maNguoiDung) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .query(`
                SELECT
                    ND.MaNguoiDung,
                    ND.TenTaiKhoan,
                    ND.TenHienThi,
                    ND.AnhDaiDien,
                    ND.DiemSo,
                    ND.MaCapBac,
                    CB.TenCapBac,

                    (
                        SELECT COUNT(*) + 1
                        FROM NguoiDung N
                        WHERE N.DiemSo > ND.DiemSo
                          AND N.TrangThai = 1
                          AND (N.DaXoa = 0 OR N.DaXoa IS NULL)
                    ) AS XepHang,

                    ISNULL(DD.ChuoiDiemDanh, 0) AS ChuoiNgay,
                    DD.NgayDiemDanh AS NgayDiemDanhCuoi

                FROM NguoiDung ND

                LEFT JOIN CapBac CB
                    ON ND.MaCapBac = CB.MaCapBac

                OUTER APPLY (
                    SELECT TOP 1
                        ChuoiDiemDanh,
                        NgayDiemDanh
                    FROM DiemDanhHangNgay
                    WHERE MaNguoiDung = ND.MaNguoiDung
                    ORDER BY NgayDiemDanh DESC
                ) DD

                WHERE ND.MaNguoiDung = @maNguoiDung
                  AND ND.TrangThai = 1
                  AND (ND.DaXoa = 0 OR ND.DaXoa IS NULL)
            `);

        return result.recordset[0];
    }

}

module.exports = NguoiDungModel;