const { sql, connectDB } = require('../config/database');

class CauHoiService {
    // Lấy danh sách câu hỏi, chủ đề và đáp án
    async getAll({ page = 1, pageSize = 20, search = '', maChuDe = null } = {}) {
        const pool = await connectDB();

        page = Math.max(1, parseInt(page) || 1);
        pageSize = Math.min(50, Math.max(1, parseInt(pageSize) || 20));

        const offset = (page - 1) * pageSize;

        const request = pool.request();

        request.input('Search', sql.NVarChar(300), `%${search}%`);
        request.input(
            'MaChuDe',
            sql.Int,
            maChuDe ? Number(maChuDe) : null
        );
        request.input('Offset', sql.Int, offset);
        request.input('PageSize', sql.Int, pageSize);

        const countResult = await request.query(`
        SELECT COUNT(*) AS TongSo
        FROM CauHoi ch
        INNER JOIN ChuDe cd ON ch.MaChuDe = cd.MaChuDe
        WHERE
            ISNULL(ch.TrangThai, 0) = 0
            AND ISNULL(cd.TrangThai, 0) = 0
            AND (@Search = '%%' OR ch.NoiDungCauHoi LIKE @Search)
            AND (@MaChuDe IS NULL OR ch.MaChuDe = @MaChuDe)
    `);

        const total = countResult.recordset[0].TongSo;

        const result = await request.query(`
        ;WITH DanhSachCauHoi AS (
            SELECT
                ch.MaCauHoi,
                ch.MaChuDe,
                cd.TenChuDe,
                ch.NoiDungCauHoi
            FROM CauHoi ch
            INNER JOIN ChuDe cd ON ch.MaChuDe = cd.MaChuDe
            WHERE
                ISNULL(ch.TrangThai, 0) = 0
                AND ISNULL(cd.TrangThai, 0) = 0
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
        LEFT JOIN DapAn da
            ON ch.MaCauHoi = da.MaCauHoi
            AND ISNULL(da.TrangThai, 0) = 0
        ORDER BY ch.MaCauHoi DESC, da.MaDapAn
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

    // Thêm câu hỏi và 4 đáp án
    async insert(data) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            const request = new sql.Request(transaction);

            request.input('MaChuDe', sql.Int, data.maChuDe);
            request.input(
                'NoiDungCauHoi',
                sql.NVarChar(300),
                data.noiDungCauHoi
            );

            const result = await request.query(`
                INSERT INTO CauHoi (MaChuDe, NoiDungCauHoi)
                OUTPUT INSERTED.MaCauHoi
                VALUES (@MaChuDe, @NoiDungCauHoi)
            `);

            const maCauHoi = result.recordset[0].MaCauHoi;

            for (const da of data.dapAn) {
                const req = new sql.Request(transaction);

                req.input('MaCauHoi', sql.Int, maCauHoi);
                req.input(
                    'NoiDungDapAn',
                    sql.NVarChar(500),
                    da.noiDungDapAn
                );
                req.input(
                    'LaDapAnDung',
                    sql.Bit,
                    da.laDapAnDung
                );

                await req.query(`
                    INSERT INTO DapAn
                        (MaCauHoi, NoiDungDapAn, LaDapAnDung)
                    VALUES
                        (@MaCauHoi, @NoiDungDapAn, @LaDapAnDung)
                `);
            }

            await transaction.commit();

            return maCauHoi;
        } catch (error) {
            await transaction.rollback();
            throw error;
        }
    }

    // Sửa câu hỏi và thay danh sách đáp án
    async update(id, data) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            const request = new sql.Request(transaction);

            request.input('MaCauHoi', sql.Int, id);
            request.input('MaChuDe', sql.Int, data.maChuDe);
            request.input(
                'NoiDungCauHoi',
                sql.NVarChar(300),
                data.noiDungCauHoi
            );

            const updateResult = await request.query(`
                UPDATE CauHoi
                SET MaChuDe = @MaChuDe,
                    NoiDungCauHoi = @NoiDungCauHoi
                WHERE MaCauHoi = @MaCauHoi
                  AND ISNULL(TrangThai, 0) = 0
            `);

            if (!updateResult.rowsAffected[0]) {
                throw new Error('Câu hỏi không tồn tại hoặc đã được xóa.');
            }

            const hideOldAnswersRequest = new sql.Request(transaction);
            hideOldAnswersRequest.input('MaCauHoi', sql.Int, id);
            await hideOldAnswersRequest.query(`
                UPDATE DapAn
                SET TrangThai = 1
                WHERE MaCauHoi = @MaCauHoi
                  AND ISNULL(TrangThai, 0) = 0
            `);

            for (const da of data.dapAn) {
                const req = new sql.Request(transaction);

                req.input('MaCauHoi', sql.Int, id);
                req.input(
                    'NoiDungDapAn',
                    sql.NVarChar(500),
                    da.noiDungDapAn
                );
                req.input(
                    'LaDapAnDung',
                    sql.Bit,
                    da.laDapAnDung
                );

                await req.query(`
                    INSERT INTO DapAn
                        (MaCauHoi, NoiDungDapAn, LaDapAnDung)
                    VALUES
                        (@MaCauHoi, @NoiDungDapAn, @LaDapAnDung)
                `);
            }

            await transaction.commit();
            return true;
        } catch (error) {
            await transaction.rollback();
            throw error;
        }
    }

    // Xóa câu hỏi
    async delete(id) {
        const pool = await connectDB();
        const transaction = new sql.Transaction(pool);

        await transaction.begin();

        try {
            const request = new sql.Request(transaction);
            request.input('MaCauHoi', sql.Int, id);

            await request.query(`
                UPDATE DapAn
                SET TrangThai = 1
                WHERE MaCauHoi = @MaCauHoi
                  AND ISNULL(TrangThai, 0) = 0
            `);

            const hideQuestion = await request.query(`
                UPDATE CauHoi
                SET TrangThai = 1
                WHERE MaCauHoi = @MaCauHoi
                  AND ISNULL(TrangThai, 0) = 0
            `);

            if (!hideQuestion.rowsAffected[0]) {
                throw new Error('Câu hỏi không tồn tại hoặc đã được xóa.');
            }

            await transaction.commit();
            return true;
        } catch (error) {
            await transaction.rollback();
            throw error;
        }
    }
}

module.exports = new CauHoiService();