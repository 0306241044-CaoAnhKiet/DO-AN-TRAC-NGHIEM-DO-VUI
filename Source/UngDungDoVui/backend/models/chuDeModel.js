
const { sql, connectDB } = require('../config/database');

class ChuDeModel {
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
                COUNT(ch.MaCauHoi) AS soCauHoi
            FROM ChuDe cd
            LEFT JOIN CauHoi ch
                ON cd.MaChuDe = ch.MaChuDe
            GROUP BY
                cd.MaChuDe,
                cd.TenChuDe,
                cd.MoTa,
                cd.IconKey
            ORDER BY cd.MaChuDe ASC
        `);

    return result.recordset;
  }
}

// Hỗ trợ cả hai kiểu sử dụng:
// ChuDeModel.layDanhSachChuDe()
// const { layDanhSachChuDe } = require(...)
module.exports = ChuDeModel;
module.exports.layDanhSachChuDe = ChuDeModel.layDanhSachChuDe;
