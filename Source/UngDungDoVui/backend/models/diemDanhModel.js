
const { sql, connectDB } = require('../config/database');

class DiemDanhModel {

    // Điểm danh và lưu dữ liệu vào SQL Server
    static async diemDanh(maNguoiDung) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        try {
            await transaction.begin(sql.ISOLATION_LEVEL.SERIALIZABLE);

            // Khóa dòng người dùng để tránh điểm danh đồng thời
            const userResult = await transaction.request()
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .query(`
                    SELECT MaNguoiDung, DiemSo
                    FROM NguoiDung WITH (UPDLOCK, HOLDLOCK)
                    WHERE MaNguoiDung = @maNguoiDung
                      AND TrangThai = 1
                      AND (DaXoa = 0 OR DaXoa IS NULL)
                `);

            if (userResult.recordset.length === 0) {
                throw new Error('Không tìm thấy người dùng hợp lệ!');
            }

            // Lấy ngày hiện tại theo thời gian SQL Server
            const dateResult = await transaction.request().query(`
                SELECT
                    CONVERT(date, GETDATE()) AS NgayHienTai
            `);

            const ngayHienTai = dateResult.recordset[0].NgayHienTai;

            // Kiểm tra đã điểm danh hôm nay chưa
            const checkResult = await transaction.request()
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .input('ngayHienTai', sql.Date, ngayHienTai)
                .query(`
                    SELECT MaDiemDanh
                    FROM DiemDanhHangNgay
                    WHERE MaNguoiDung = @maNguoiDung
                      AND NgayDiemDanh = @ngayHienTai
                `);

            if (checkResult.recordset.length > 0) {
                await transaction.rollback();

                return {
                    daDiemDanh: true,
                    message: 'Bạn đã điểm danh hôm nay rồi!'
                };
            }

            // Lấy lần điểm danh gần nhất
            const lastResult = await transaction.request()
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .query(`
                    SELECT TOP 1
                        NgayDiemDanh,
                        ChuoiDiemDanh
                    FROM DiemDanhHangNgay
                    WHERE MaNguoiDung = @maNguoiDung
                    ORDER BY NgayDiemDanh DESC
                `);

            let chuoiNgay = 1;

            if (lastResult.recordset.length > 0) {
                const lanCuoi = lastResult.recordset[0];

                const khoangCach = await transaction.request()
                    .input('ngayCuoi', sql.Date, lanCuoi.NgayDiemDanh)
                    .input('ngayHienTai', sql.Date, ngayHienTai)
                    .query(`
                        SELECT DATEDIFF(
                            DAY,
                            @ngayCuoi,
                            @ngayHienTai
                        ) AS SoNgay
                    `);

                const soNgay = khoangCach.recordset[0].SoNgay;

                if (soNgay === 1) {
                    chuoiNgay = lanCuoi.ChuoiDiemDanh + 1;
                } else {
                    chuoiNgay = 1;
                }
            }

            // Ngày thứ 5 trong chu kỳ được nhân đôi điểm
            const ngayTrongChuKy = ((chuoiNgay - 1) % 7) + 1;
            const diemNhan = ngayTrongChuKy === 5 ? 2 : 1;

            // Lưu lịch sử điểm danh
            await transaction.request()
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .input('ngayHienTai', sql.Date, ngayHienTai)
                .input('diemNhan', sql.Int, diemNhan)
                .input('chuoiNgay', sql.Int, chuoiNgay)
                .query(`
                    INSERT INTO DiemDanhHangNgay (
                        MaNguoiDung,
                        NgayDiemDanh,
                        DiemNhan,
                        ChuoiDiemDanh
                    )
                    VALUES (
                        @maNguoiDung,
                        @ngayHienTai,
                        @diemNhan,
                        @chuoiNgay
                    )
                `);

            // Cộng điểm và cập nhật cấp bậc
            await transaction.request()
                .input('maNguoiDung', sql.Int, maNguoiDung)
                .input('diemNhan', sql.Int, diemNhan)
                .query(`
                    UPDATE NguoiDung
                    SET
                        DiemSo = DiemSo + @diemNhan,
                        MaCapBac = (
                            SELECT TOP 1 MaCapBac
                            FROM CapBac
                            WHERE DiemYeuCau <= (
                                SELECT DiemSo + @diemNhan
                                FROM NguoiDung
                                WHERE MaNguoiDung = @maNguoiDung
                            )
                            ORDER BY DiemYeuCau DESC
                        )
                    WHERE MaNguoiDung = @maNguoiDung
                `);

            await transaction.commit();

            return {
                daDiemDanh: false,
                diemNhan,
                chuoiNgay,
                ngayTrongChuKy,
                message: `Điểm danh thành công! Bạn nhận được ${diemNhan} điểm.`
            };

        } catch (error) {
            if (transaction._aborted !== true) {
                try {
                    await transaction.rollback();
                } catch (_) { }
            }

            throw error;
        }
    }
    // Lấy thông tin điểm danh của người dùng
    static async layThongTinDiemDanh(maNguoiDung) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('maNguoiDung', sql.Int, maNguoiDung)
            .query(`
            SELECT TOP 1
                ChuoiDiemDanh,
                NgayDiemDanh,
                DiemNhan,
                CASE
                    WHEN NgayDiemDanh = CONVERT(date, GETDATE())
                    THEN 1
                    ELSE 0
                END AS DaDiemDanh
            FROM DiemDanhHangNgay
            WHERE MaNguoiDung = @maNguoiDung
            ORDER BY NgayDiemDanh DESC
        `);

        if (result.recordset.length === 0) {
            return {
                chuoiNgay: 0,
                daDiemDanh: false,
                ngayDiemDanh: null
            };
        }

        const data = result.recordset[0];

        return {
            chuoiNgay: data.ChuoiDiemDanh,
            daDiemDanh: data.DaDiemDanh === 1,
            ngayDiemDanh: data.NgayDiemDanh,
            diemNhan: data.DiemNhan
        };
    }
}

module.exports = DiemDanhModel;
