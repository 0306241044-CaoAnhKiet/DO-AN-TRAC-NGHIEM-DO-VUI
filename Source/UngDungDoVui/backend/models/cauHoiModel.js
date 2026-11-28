const { sql, connectDB } = require('../config/database');

async function layCauHoiTheoChuDe(maChuDe) {
  const pool = await connectDB();
  const result = await pool
    .request()
    .input('maChuDe', sql.Int, maChuDe)
    .query(`
      SELECT
        ch.MaCauHoi,
        ch.MaChuDe,
        cd.TenChuDe,
        ch.NoiDungCauHoi,
        da.MaDapAn,
        da.NoiDungDapAn,
        da.LaDapAnDung
      FROM CauHoi ch
      INNER JOIN ChuDe cd ON ch.MaChuDe = cd.MaChuDe
      LEFT JOIN DapAn da
        ON ch.MaCauHoi = da.MaCauHoi
        AND ISNULL(da.TrangThai, 0) = 0
      WHERE ch.MaChuDe = @maChuDe
        AND ISNULL(cd.TrangThai, 0) = 0
        AND ISNULL(ch.TrangThai, 0) = 0
      ORDER BY ch.MaCauHoi ASC, da.MaDapAn ASC
    `);

  const mapCauHoi = new Map();

  for (const row of result.recordset) {
    if (!mapCauHoi.has(row.MaCauHoi)) {
      mapCauHoi.set(row.MaCauHoi, {
        id: row.MaCauHoi.toString(),
        chuDeId: row.MaChuDe.toString(),
        tenChuDe: row.TenChuDe,
        noiDung: row.NoiDungCauHoi,
        danhSachDapAn: [],
      });
    }

    if (row.MaDapAn != null) {
      mapCauHoi.get(row.MaCauHoi).danhSachDapAn.push({
        maDapAn: row.MaDapAn.toString(),
        noiDung: row.NoiDungDapAn,
        laDapAnDung: Boolean(row.LaDapAnDung),
      });
    }
  }

  return Array.from(mapCauHoi.values());
}

module.exports = { layCauHoiTheoChuDe };