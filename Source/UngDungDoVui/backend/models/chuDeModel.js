const { sql, connectDB } = require('../config/database');

class ChuDeModel {
    static async layDanhSachChuDe() {
        const pool = await connectDB();

        const result = await pool.request().query(`
            SELECT
                MaChuDe,
                TenChuDe,
                MoTa,
                IconKey
            FROM ChuDe
            ORDER BY MaChuDe ASC
        `);

        return result.recordset;
    }
}

module.exports = ChuDeModel;