const { sql, connectDB } = require('../config/database');

async function layDanhSachChuDe() {
  const pool = await connectDB();
  const result = await pool.request().query(`
    SELECT
      cd.MaChuDe AS id,
      cd.TenChuDe AS tenChuDe,
      COUNT(ch.MaCauHoi) AS soCauHoi
    FROM ChuDe cd
    LEFT JOIN CauHoi ch ON cd.MaChuDe = ch.MaChuDe
    GROUP BY cd.MaChuDe, cd.TenChuDe
    ORDER BY cd.MaChuDe ASC
  `);
  return result.recordset;
}

module.exports = { layDanhSachChuDe };