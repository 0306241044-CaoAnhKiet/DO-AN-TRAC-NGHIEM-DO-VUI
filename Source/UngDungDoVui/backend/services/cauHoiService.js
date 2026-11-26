const { sql, connectDB } = require('../config/database');

function taoLoi(message, statusCode = 400) {
    const error = new Error(message);
    error.statusCode = statusCode;
    return error;
}

class CauHoiService {
    // LẤY DANH SÁCH CÂU HỎI CÒN HOẠT ĐỘNG CHO MÀN HÌNH QUẢN TRỊ
    async getAll({ page = 1, pageSize = 20, search = '', maChuDe = null } = {}) {
        const pool = await connectDB();

        page = Math.max(1, parseInt(page) || 1);
        pageSize = Math.min(50, Math.max(1, parseInt(pageSize) || 20));

        const offset = (page - 1) * pageSize;
        const request = pool.request();

        request.input('Search', sql.NVarChar(300), `%${search}%`);
        request.input('MaChuDe', sql.Int, maChuDe ? Number(maChuDe) : null);
        request.input('Offset', sql.Int, offset);
        request.input('PageSize', sql.Int, pageSize);

        const countResult = await request.query(`
            SELECT COUNT(*) AS TongSo
            FROM dbo.CauHoi ch
            INNER JOIN dbo.ChuDe cd ON ch.MaChuDe = cd.MaChuDe
            WHERE ch.TrangThai = 0
              AND cd.TrangThai = 0
              AND (@Search = '%%' OR ch.NoiDungCauHoi LIKE @Search)
              AND (@MaChuDe IS NULL OR ch.MaChuDe = @MaChuDe);
        `);

        const total = countResult.recordset[0].TongSo;

        const result = await request.query(`
            ;WITH DanhSachCauHoi AS (
                SELECT
                    ch.MaCauHoi,
                    ch.MaChuDe,
                    cd.TenChuDe,
                    ch.NoiDungCauHoi
                FROM dbo.CauHoi ch
                INNER JOIN dbo.ChuDe cd ON ch.MaChuDe = cd.MaChuDe
                WHERE ch.TrangThai = 0
                  AND cd.TrangThai = 0
                  AND (@Search = '%%' OR ch.NoiDungCauHoi LIKE @Search)
                  AND (@MaChuDe IS NULL OR ch.MaChuDe = @MaChuDe)
                ORDER BY ch.MaCauHoi DESC
                OFFSET @Offset ROWS
                FETCH NEXT @PageSize ROWS ONLY
            )
            SELECT
                ch.MaCauHoi,
                ch.MaChuDe,
                ch.TenChuDe,
                ch.NoiDungCauHoi,
                da.MaDapAn,
                da.NoiDungDapAn,
                da.LaDapAnDung
            FROM DanhSachCauHoi ch
            LEFT JOIN dbo.DapAn da
                ON ch.MaCauHoi = da.MaCauHoi
                AND da.TrangThai = 0
            ORDER BY ch.MaCauHoi DESC, da.MaDapAn;
        `);

        const map = new Map();

        for (const row of result.recordset) {
            if (!map.has(row.MaCauHoi)) {
                map.set(row.MaCauHoi, {
                    maCauHoi: row.MaCauHoi,
                    maChuDe: row.MaChuDe,
                    tenChuDe: row.TenChuDe,
                    noiDungCauHoi: row.NoiDungCauHoi,
                    dapAn: []
                });
            }

            if (row.MaDapAn != null) {
                map.get(row.MaCauHoi).dapAn.push({
                    maDapAn: row.MaDapAn,
                    noiDungDapAn: row.NoiDungDapAn,
                    laDapAnDung: row.LaDapAnDung
                });
            }
        }

        return {
            items: Array.from(map.values()),
            pagination: {
                page,
                pageSize,
                total,
                totalPages: Math.ceil(total / pageSize)
            }
        };
    }

    // THÊM CÂU HỎI VÀ 4 ĐÁP ÁN
    async insert(data) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            const checkTopic = await new sql.Request(transaction)
                .input('MaChuDe', sql.Int, data.maChuDe)
                .query(`
                    SELECT MaChuDe
                    FROM dbo.ChuDe
                    WHERE MaChuDe = @MaChuDe
                      AND TrangThai = 0;
                `);

            if (checkTopic.recordset.length === 0) {
                throw taoLoi('Chủ đề không tồn tại hoặc đã được ẩn.', 409);
            }

            const insertQuestion = await new sql.Request(transaction)
                .input('MaChuDe', sql.Int, data.maChuDe)
                .input('NoiDungCauHoi', sql.NVarChar(300), data.noiDungCauHoi)
                .query(`
                    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi, TrangThai)
                    OUTPUT INSERTED.MaCauHoi
                    VALUES (@MaChuDe, @NoiDungCauHoi, 0);
                `);

            const maCauHoi = insertQuestion.recordset[0].MaCauHoi;

            for (const da of data.dapAn) {
                await new sql.Request(transaction)
                    .input('MaCauHoi', sql.Int, maCauHoi)
                    .input('NoiDungDapAn', sql.NVarChar(500), da.noiDungDapAn)
                    .input('LaDapAnDung', sql.Bit, da.laDapAnDung)
                    .query(`
                        INSERT INTO dbo.DapAn
                            (MaCauHoi, NoiDungDapAn, LaDapAnDung, TrangThai)
                        VALUES
                            (@MaCauHoi, @NoiDungDapAn, @LaDapAnDung, 0);
                    `);
            }

            await transaction.commit();
            return maCauHoi;
        } catch (error) {
            await transaction.rollback();
            throw error;
        }
    }

    // SỬA CÂU HỎI THEO CƠ CHẾ TẠO PHIÊN BẢN MỚI
    // Bản cũ và đáp án cũ vẫn được giữ để User xem lại bài đã làm.
    async update(id, data) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            // Khóa bản ghi câu hỏi trong transaction để tránh hai thao tác sửa/xóa đồng thời.
            const checkQuestion = await new sql.Request(transaction)
                .input('MaCauHoi', sql.Int, id)
                .query(`
                    SELECT MaCauHoi
                    FROM dbo.CauHoi WITH (UPDLOCK, HOLDLOCK)
                    WHERE MaCauHoi = @MaCauHoi
                      AND TrangThai = 0;
                `);

            if (checkQuestion.recordset.length === 0) {
                throw taoLoi('Không tìm thấy câu hỏi hoặc câu hỏi đã được ẩn.', 404);
            }

            const checkTopic = await new sql.Request(transaction)
                .input('MaChuDe', sql.Int, data.maChuDe)
                .query(`
                    SELECT MaChuDe
                    FROM dbo.ChuDe
                    WHERE MaChuDe = @MaChuDe
                      AND TrangThai = 0;
                `);

            if (checkTopic.recordset.length === 0) {
                throw taoLoi('Chủ đề không tồn tại hoặc đã được ẩn.', 409);
            }

            // Đánh dấu bản cũ và các đáp án cũ là đã ẩn, không DELETE.
            await new sql.Request(transaction)
                .input('MaCauHoi', sql.Int, id)
                .query(`
                    UPDATE dbo.DapAn
                    SET TrangThai = 1
                    WHERE MaCauHoi = @MaCauHoi
                      AND TrangThai = 0;

                    UPDATE dbo.CauHoi
                    SET TrangThai = 1
                    WHERE MaCauHoi = @MaCauHoi
                      AND TrangThai = 0;
                `);

            // Tạo phiên bản câu hỏi mới với ID mới.
            const insertQuestion = await new sql.Request(transaction)
                .input('MaChuDe', sql.Int, data.maChuDe)
                .input('NoiDungCauHoi', sql.NVarChar(300), data.noiDungCauHoi)
                .query(`
                    INSERT INTO dbo.CauHoi (MaChuDe, NoiDungCauHoi, TrangThai)
                    OUTPUT INSERTED.MaCauHoi
                    VALUES (@MaChuDe, @NoiDungCauHoi, 0);
                `);

            const maCauHoiMoi = insertQuestion.recordset[0].MaCauHoi;

            // Đáp án mới có ID mới; ID đáp án cũ vẫn còn cho lịch sử trả lời.
            for (const da of data.dapAn) {
                await new sql.Request(transaction)
                    .input('MaCauHoi', sql.Int, maCauHoiMoi)
                    .input('NoiDungDapAn', sql.NVarChar(500), da.noiDungDapAn)
                    .input('LaDapAnDung', sql.Bit, da.laDapAnDung)
                    .query(`
                        INSERT INTO dbo.DapAn
                            (MaCauHoi, NoiDungDapAn, LaDapAnDung, TrangThai)
                        VALUES
                            (@MaCauHoi, @NoiDungDapAn, @LaDapAnDung, 0);
                    `);
            }

            await transaction.commit();
            return maCauHoiMoi;
        } catch (error) {
            await transaction.rollback();
            throw error;
        }
    }

    // ẨN CÂU HỎI VÀ ĐÁP ÁN, KHÔNG XÓA LỊCH SỬ USER
    async delete(id) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            const check = await new sql.Request(transaction)
                .input('MaCauHoi', sql.Int, id)
                .query(`
                    SELECT MaCauHoi
                    FROM dbo.CauHoi WITH (UPDLOCK, HOLDLOCK)
                    WHERE MaCauHoi = @MaCauHoi
                      AND TrangThai = 0;
                `);

            if (check.recordset.length === 0) {
                throw taoLoi('Không tìm thấy câu hỏi hoặc câu hỏi đã được ẩn.', 404);
            }

            await new sql.Request(transaction)
                .input('MaCauHoi', sql.Int, id)
                .query(`
                    UPDATE dbo.DapAn
                    SET TrangThai = 1
                    WHERE MaCauHoi = @MaCauHoi
                      AND TrangThai = 0;

                    UPDATE dbo.CauHoi
                    SET TrangThai = 1
                    WHERE MaCauHoi = @MaCauHoi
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

module.exports = new CauHoiService();
