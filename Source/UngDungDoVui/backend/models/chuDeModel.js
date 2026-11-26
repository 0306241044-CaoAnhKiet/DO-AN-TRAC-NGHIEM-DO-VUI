const { sql, connectDB } = require('../config/database');

class ChuDeModel {

    static async getAll() {
        const pool = await connectDB();

        const result = await pool.request().query(`
            SELECT
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey,
                COUNT(ch.MaCauHoi) AS SoLuongCauHoi
            FROM dbo.ChuDe cd
            LEFT JOIN dbo.CauHoi ch
                ON cd.MaChuDe = ch.MaChuDe
                AND ch.TrangThai = 0
            WHERE cd.TrangThai = 0
            GROUP BY
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey
            ORDER BY cd.MaChuDe DESC;
        `);

        return result.recordset;
    }

    // LẤY DANH SÁCH CHỦ ĐỀ CHO USER VÀ MÀN HÌNH QUẢN TRỊ
    static async layDanhSachChuDe() {
        const pool = await connectDB();

        const result = await pool.request().query(`
            SELECT
                cd.MaChuDe,
                cd.MaChuDe AS id,
                cd.TenChuDe,
                cd.TenChuDe AS tenChuDe,
                cd.MoTa,
                cd.IconKey,
                COUNT(ch.MaCauHoi) AS soCauHoi,
                COUNT(ch.MaCauHoi) AS SoLuongCauHoi
            FROM dbo.ChuDe cd
            LEFT JOIN dbo.CauHoi ch
                ON cd.MaChuDe = ch.MaChuDe
                AND ch.TrangThai = 0
            WHERE cd.TrangThai = 0
            GROUP BY
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey
            ORDER BY cd.MaChuDe ASC;
        `);

        return result.recordset;
    }

    // LẤY CHỦ ĐỀ THEO MÃ (CHỈ LẤY CHỦ ĐỀ CÒN HOẠT ĐỘNG)
    static async getById(maChuDe) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('MaChuDe', sql.Int, maChuDe)
            .query(`
                SELECT
                    cd.MaChuDe,
                    cd.TenChuDe,
                    cd.MoTa,
                    cd.IconKey,
                    COUNT(ch.MaCauHoi) AS SoLuongCauHoi
                FROM dbo.ChuDe cd
                LEFT JOIN dbo.CauHoi ch
                    ON cd.MaChuDe = ch.MaChuDe
                    AND ch.TrangThai = 0
                WHERE cd.MaChuDe = @MaChuDe
                  AND cd.TrangThai = 0
                GROUP BY
                    cd.MaChuDe,
                    cd.TenChuDe,
                    cd.MoTa,
                    cd.IconKey;
            `);

        return result.recordset[0] || null;
    }

    // THÊM CHỦ ĐỀ
    static async create(tenChuDe, moTa, iconKey) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('TenChuDe', sql.NVarChar(100), tenChuDe)
            .input('MoTa', sql.NVarChar(500), moTa)
            .input('IconKey', sql.NVarChar(50), iconKey)
            .query(`
                INSERT INTO dbo.ChuDe (TenChuDe, MoTa, IconKey, TrangThai)
                OUTPUT
                    INSERTED.MaChuDe,
                    INSERTED.TenChuDe,
                    INSERTED.MoTa,
                    INSERTED.IconKey
                VALUES (@TenChuDe, @MoTa, @IconKey, 0);
            `);

        return result.recordset[0];
    }

    // CẬP NHẬT THÔNG TIN CHỦ ĐỀ
    static async update(maChuDe, tenChuDe, moTa, iconKey) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('MaChuDe', sql.Int, maChuDe)
            .input('TenChuDe', sql.NVarChar(100), tenChuDe)
            .input('MoTa', sql.NVarChar(500), moTa)
            .input('IconKey', sql.NVarChar(50), iconKey)
            .query(`
                UPDATE dbo.ChuDe
                SET
                    TenChuDe = @TenChuDe,
                    MoTa = @MoTa,
                    IconKey = @IconKey
                OUTPUT
                    INSERTED.MaChuDe,
                    INSERTED.TenChuDe,
                    INSERTED.MoTa,
                    INSERTED.IconKey
                WHERE MaChuDe = @MaChuDe
                  AND TrangThai = 0;
            `);

        return result.recordset[0] || null;
    }

    // ẨN CHỦ ĐỀ THAY VÌ XÓA CỨNG ĐỂ GIỮ LỊCH SỬ USER
    static async remove(maChuDe) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            const checkRequest = new sql.Request(transaction);
            checkRequest.input('MaChuDe', sql.Int, maChuDe);

            const check = await checkRequest.query(`
                SELECT MaChuDe
                FROM dbo.ChuDe WITH (UPDLOCK, HOLDLOCK)
                WHERE MaChuDe = @MaChuDe
                  AND TrangThai = 0;
            `);

            if (check.recordset.length === 0) {
                const error = new Error('Không tìm thấy chủ đề hoặc chủ đề đã được ẩn.');
                error.statusCode = 404;
                throw error;
            }

            const updateRequest = new sql.Request(transaction);
            updateRequest.input('MaChuDe', sql.Int, maChuDe);

            await updateRequest.query(`
                -- Ẩn tất cả đáp án của các phiên bản câu hỏi thuộc chủ đề
                UPDATE da
                SET da.TrangThai = 1
                FROM dbo.DapAn da
                INNER JOIN dbo.CauHoi ch
                    ON ch.MaCauHoi = da.MaCauHoi
                WHERE ch.MaChuDe = @MaChuDe
                  AND da.TrangThai = 0;

                -- Ẩn tất cả câu hỏi của chủ đề
                UPDATE dbo.CauHoi
                SET TrangThai = 1
                WHERE MaChuDe = @MaChuDe
                  AND TrangThai = 0;

                -- Ẩn chủ đề, không xóa bản ghi đang được BaiLam/XepHangChuDe tham chiếu
                UPDATE dbo.ChuDe
                SET TrangThai = 1
                WHERE MaChuDe = @MaChuDe
                  AND TrangThai = 0;
            `);

            await transaction.commit();
            return true;
        } catch (error) {
            await transaction.rollback();
            throw error;
        }
    }
}

module.exports = ChuDeModel;
module.exports.layDanhSachChuDe = ChuDeModel.layDanhSachChuDe;
