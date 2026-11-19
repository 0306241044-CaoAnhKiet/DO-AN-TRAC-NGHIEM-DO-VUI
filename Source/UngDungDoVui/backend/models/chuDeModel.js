const { poolPromise } = require('../config/db');

const layTatCaChuDe = async () => {
  const pool = await poolPromise;
  const result = await pool.request().query(`
    SELECT 
      cd.MaChuDe, 
      cd.TenChuDe, 
      COUNT(ch.MaCauHoi) AS SoCauHoi
    FROM ChuDe cd
    LEFT JOIN CauHoi ch ON cd.MaChuDe = ch.MaChuDe
    GROUP BY cd.MaChuDe, cd.TenChuDe
    ORDER BY cd.MaChuDe ASC
  `);
  return result.recordset;
};

module.exports = { layTatCaChuDe };