const { sql, poolPromise } = require('../config/database');

// LẤY TẤT CẢ CHỦ ĐỀ KÈM MÔ TẢ, BIỂU TƯỢNG VÀ SỐ LƯỢNG CÂU HỎI
async function getAll() {
    const pool = await poolPromise;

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
        GROUP BY
            cd.MaChuDe,
            cd.TenChuDe,
            cd.MoTa,
            cd.IconKey
        ORDER BY cd.MaChuDe DESC
    `);

    return result.recordset;
}

// LẤY CHI TIẾT MỘT CHỦ ĐỀ
async function getById(maChuDe) {
    const pool = await poolPromise;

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
            WHERE cd.MaChuDe = @MaChuDe
            GROUP BY
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey
        `);

    return result.recordset[0] || null;
}

// THÊM CHỦ ĐỀ
async function create(tenChuDe, moTa, iconKey) {
    const pool = await poolPromise;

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
async function update(maChuDe, tenChuDe, moTa, iconKey) {
    const pool = await poolPromise;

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

// KIỂM TRA CHỦ ĐỀ CÓ DỮ LIỆU LIÊN QUAN KHÔNG
async function hasRelatedData(maChuDe) {
    const pool = await poolPromise;

    const result = await pool.request()
        .input('MaChuDe', sql.Int, maChuDe)
        .query(`
            SELECT
                CASE
                    WHEN EXISTS (
                        SELECT 1
                        FROM CauHoi
                        WHERE MaChuDe = @MaChuDe
                    )
                    OR EXISTS (
                        SELECT 1
                        FROM BaiLam
                        WHERE MaChuDe = @MaChuDe
                    )
                    OR EXISTS (
                        SELECT 1
                        FROM XepHangChuDe
                        WHERE MaChuDe = @MaChuDe
                    )
                    THEN 1
                    ELSE 0
                END AS CoDuLieuLienQuan
        `);

    return result.recordset[0].CoDuLieuLienQuan === 1;
}

// XÓA CHỦ ĐỀ
async function remove(maChuDe) {
    const pool = await poolPromise;

    await pool.request()
        .input('MaChuDe', sql.Int, maChuDe)
        .query(`
            DELETE FROM ChuDe
            WHERE MaChuDe = @MaChuDe
        `);
}

module.exports = {
    getAll,
    getById,
    create,
    update,
    hasRelatedData,
    remove
};
