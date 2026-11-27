const { sql, connectDB } = require('../config/database');

class ChuDeModel {

    // LẤY DANH SÁCH CHỦ ĐỀ (PHỤC VỤ QUẢN LÝ)
    static async getAll() {
        const pool = await connectDB();

        const result = await pool.request().query(`
            SELECT
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey,
                COUNT(ch.MaCauHoi) AS SoLuongCauHoi
            FROM ChuDe cd
            LEFT JOIN CauHoi ch
                ON cd.MaChuDe = ch.MaChuDe
                AND ISNULL(ch.TrangThai, 0) = 0
            WHERE ISNULL(cd.TrangThai, 0) = 0
            GROUP BY
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey
            ORDER BY cd.MaChuDe DESC
        `);

        return result.recordset;
    }

    // LẤY DANH SÁCH CHỦ ĐỀ (PHỤC VỤ NGƯỜI DÙNG)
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
            FROM ChuDe cd
            LEFT JOIN CauHoi ch
                ON cd.MaChuDe = ch.MaChuDe
                AND ISNULL(ch.TrangThai, 0) = 0
            WHERE ISNULL(cd.TrangThai, 0) = 0
            GROUP BY
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey
            ORDER BY cd.MaChuDe ASC
        `);

        return result.recordset;
    }

    // LẤY CHỦ ĐỀ THEO MÃ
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
                FROM ChuDe cd
                LEFT JOIN CauHoi ch
                    ON cd.MaChuDe = ch.MaChuDe
                    AND ISNULL(ch.TrangThai, 0) = 0
                WHERE cd.MaChuDe = @MaChuDe
                  AND ISNULL(cd.TrangThai, 0) = 0
                GROUP BY
                    cd.MaChuDe,
                    cd.TenChuDe,
                    cd.MoTa,
                    cd.IconKey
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
                INSERT INTO ChuDe (TenChuDe, MoTa, IconKey)
                OUTPUT
                    INSERTED.MaChuDe,
                    INSERTED.TenChuDe,
                    INSERTED.MoTa,
                    INSERTED.IconKey
                VALUES (@TenChuDe, @MoTa, @IconKey)
            `);

        return result.recordset[0];
    }

    // CẬP NHẬT CHỦ ĐỀ
    static async update(maChuDe, tenChuDe, moTa, iconKey) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('MaChuDe', sql.Int, maChuDe)
            .input('TenChuDe', sql.NVarChar(100), tenChuDe)
            .input('MoTa', sql.NVarChar(500), moTa)
            .input('IconKey', sql.NVarChar(50), iconKey)
            .query(`
                UPDATE ChuDe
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
            `);

        return result.recordset[0] || null;
    }

    // KIỂM TRA DỮ LIỆU LIÊN QUAN
    static async hasRelatedData(maChuDe) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('MaChuDe', sql.Int, maChuDe)
            .query(`
                SELECT
                    CASE
                        WHEN EXISTS (
                            SELECT 1 FROM CauHoi
                            WHERE MaChuDe = @MaChuDe
                        )
                        OR EXISTS (
                            SELECT 1 FROM BaiLam
                            WHERE MaChuDe = @MaChuDe
                        )
                        OR EXISTS (
                            SELECT 1 FROM XepHangChuDe
                            WHERE MaChuDe = @MaChuDe
                        )
                        THEN 1
                        ELSE 0
                    END AS CoDuLieuLienQuan
            `);

        return result.recordset[0].CoDuLieuLienQuan === 1;
    }

    // XÓA MỀM CHỦ ĐỀ
    static async remove(maChuDe) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        try {
            await transaction.begin();

            // 1. Xóa mềm đáp án thuộc các câu hỏi của chủ đề
            await new sql.Request(transaction)
                .input('MaChuDe', sql.Int, maChuDe)
                .query(`
                    UPDATE da
                    SET da.TrangThai = 1
                    FROM DapAn da
                    INNER JOIN CauHoi ch
                        ON da.MaCauHoi = ch.MaCauHoi
                    WHERE ch.MaChuDe = @MaChuDe
                      AND ISNULL(da.TrangThai, 0) = 0
                `);

            // 2. Xóa mềm câu hỏi thuộc chủ đề
            await new sql.Request(transaction)
                .input('MaChuDe', sql.Int, maChuDe)
                .query(`
                    UPDATE CauHoi
                    SET TrangThai = 1
                    WHERE MaChuDe = @MaChuDe
                      AND ISNULL(TrangThai, 0) = 0
                `);

            // 3. Xóa mềm chủ đề
            await new sql.Request(transaction)
                .input('MaChuDe', sql.Int, maChuDe)
                .query(`
                    UPDATE ChuDe
                    SET TrangThai = 1
                    WHERE MaChuDe = @MaChuDe
                      AND ISNULL(TrangThai, 0) = 0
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