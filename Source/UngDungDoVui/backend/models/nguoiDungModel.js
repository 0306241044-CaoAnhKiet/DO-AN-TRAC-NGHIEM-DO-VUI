const { sql, connectDB } = require('../config/database');

class NguoiDungModel {

    // Tìm người dùng theo tên tài khoản hoặc số điện thoại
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
                    DaXoa,
                    TrangThaiDN
                FROM NguoiDung
                WHERE TenTaiKhoan = @tenTaiKhoan
                   OR SDT = @sdt
            `);

        return result.recordset[0];
    }

    // Tự động mở khóa tài khoản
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

    // Thêm người dùng mới và tạo dữ liệu mặc định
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

            // 2. Tạo xếp hạng 0 điểm cho tất cả chủ đề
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

            // 3. Tạo thống kê mặc định
            await new sql.Request(transaction)
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .query(`
                    INSERT INTO ThongKeNguoiDung (
                        MaNguoiDung,
                        SoCauDaTraLoi,
                        TongCauDung,
                        TongCauSai
                    )
                    VALUES (
                        @maNguoiDung,
                        0,
                        0,
                        0
                    )
                `);

            // 4. Tạo giao diện mặc định là Sáng
            await new sql.Request(transaction)
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .query(`
                    INSERT INTO CaiDat (
                        MaNguoiDung,
                        GiaoDien
                    )
                    VALUES (
                        @maNguoiDung,
                        N'Sáng'
                    )
                `);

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

    // Lấy thông tin hồ sơ người dùng
    static async layThongTinHoSo(maNguoiDung) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .query(`
                SELECT
                    ND.MaNguoiDung AS maNguoiDung,
                    ND.TenTaiKhoan AS tenTaiKhoan,
                    ND.TenHienThi AS tenHienThi,
                    ND.SDT AS soDienThoai,
                    ND.AnhDaiDien AS anhDaiDien,
                    ND.DiemSo AS diemSo,

                    CB.TenCapBac AS tenCapBac,

                    ISNULL(DD.ChuoiDiemDanh, 0) AS chuoiNgay,

                    ISNULL(TK.SoCauDaTraLoi, 0) AS soCauDaTraLoi,
                    ISNULL(TK.TongCauDung, 0) AS soCauDung,
                    ISNULL(TK.TongCauSai, 0) AS soCauSai

                FROM NguoiDung ND

                LEFT JOIN CapBac CB
                    ON ND.MaCapBac = CB.MaCapBac

                OUTER APPLY (
                    SELECT TOP 1
                        ChuoiDiemDanh
                    FROM DiemDanhHangNgay
                    WHERE MaNguoiDung = ND.MaNguoiDung
                    ORDER BY NgayDiemDanh DESC
                ) DD

                OUTER APPLY (
                    SELECT TOP 1
                        SoCauDaTraLoi,
                        TongCauDung,
                        TongCauSai
                    FROM ThongKeNguoiDung
                    WHERE MaNguoiDung = ND.MaNguoiDung
                    ORDER BY MaThongKe DESC
                ) TK

                WHERE ND.MaNguoiDung = @maNguoiDung
                  AND ND.TrangThai = 1
                  AND (ND.DaXoa = 0 OR ND.DaXoa IS NULL)
            `);

        return result.recordset[0];
    }

    // Tìm người dùng theo mã để đổi mật khẩu
    static async timNguoiDungTheoMa(maNguoiDung) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .query(`
                SELECT
                    MaNguoiDung,
                    MatKhau,
                    TrangThai,
                    DaXoa
                FROM NguoiDung
                WHERE MaNguoiDung = @maNguoiDung
            `);

        return result.recordset[0];
    }

    // Cập nhật tên hiển thị và số điện thoại
    static async capNhatThongTinHoSo(
        maNguoiDung,
        tenHienThi,
        soDienThoai
    ) {
        const pool = await connectDB();

        // Kiểm tra người dùng tồn tại và đang hoạt động
        const nguoiDung = await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .query(`
                SELECT MaNguoiDung
                FROM NguoiDung
                WHERE MaNguoiDung = @maNguoiDung
                  AND TrangThai = 1
                  AND (DaXoa = 0 OR DaXoa IS NULL)
            `);

        if (nguoiDung.recordset.length === 0) {
            const error = new Error('Không tìm thấy tài khoản người dùng!');
            error.statusCode = 404;
            throw error;
        }

        // Kiểm tra số điện thoại có bị trùng không
        if (soDienThoai) {
            const trungSDT = await pool.request()
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .input('sdt', sql.VarChar(15), soDienThoai)
                .query(`
                    SELECT MaNguoiDung
                    FROM NguoiDung
                    WHERE SDT = @sdt
                      AND MaNguoiDung <> @maNguoiDung
                      AND (DaXoa = 0 OR DaXoa IS NULL)
                `);

            if (trungSDT.recordset.length > 0) {
                const error = new Error('Số điện thoại đã được sử dụng!');
                error.statusCode = 409;
                throw error;
            }
        }

        // Chỉ cập nhật trường được nhập
        await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .input('tenHienThi', sql.NVarChar(200), tenHienThi)
            .input('sdt', sql.VarChar(15), soDienThoai)
            .query(`
                UPDATE NguoiDung
                SET
                    TenHienThi = COALESCE(@tenHienThi, TenHienThi),
                    SDT = COALESCE(@sdt, SDT)
                WHERE MaNguoiDung = @maNguoiDung
            `);

        return true;
    }

    // Chuyển TrangThaiDN từ 1 (chưa đăng nhập) sang 0 (đang đăng nhập)
    // Trả về true nếu chuyển thành công, false nếu đã có thiết bị khác đăng nhập
    static async chuyenTrangThaiDangNhap(maNguoiDung) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .query(`
                UPDATE NguoiDung
                SET TrangThaiDN = 0
                WHERE MaNguoiDung = @maNguoiDung
                  AND ISNULL(TrangThaiDN, 1) = 1
            `);

        return (result.rowsAffected[0] || 0) > 0;
    }

    // Cập nhật trạng thái đăng nhập (1 = chưa đăng nhập / đã đăng xuất, 0 = đang đăng nhập)
    static async capNhatTrangThaiDN(maNguoiDung, trangThaiDN) {
        const pool = await connectDB();

        await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .input('trangThaiDN', sql.Bit, trangThaiDN)
            .query(`
                UPDATE NguoiDung
                SET TrangThaiDN = @trangThaiDN
                WHERE MaNguoiDung = @maNguoiDung
            `);

        return true;
    }
}

module.exports = NguoiDungModel;