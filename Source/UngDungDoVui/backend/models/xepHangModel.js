const { sql, connectDB } = require('../config/database');

async function layDanhMuc() {
  const pool = await connectDB();

  const result = await pool.request().query(`
    SELECT MaChuDe AS maChuDe, TenChuDe AS tenChuDe
    FROM ChuDe
    WHERE ISNULL(TrangThai, 0) = 0
    ORDER BY MaChuDe ASC
  `);

  return result.recordset;
}

async function layBangXepHang(maChuDe) {
  const pool = await connectDB();

  const request = pool.request();
  request.input('maChuDe', sql.Int, maChuDe);

  const result = await request.query(`
    SELECT
      ROW_NUMBER() OVER (
        ORDER BY ISNULL(xh.DiemSo, 0) DESC, xh.MaXepHang ASC
      ) AS hang,
      xh.MaXepHang AS maXepHang,
      xh.MaChuDe AS maChuDe,
      nd.MaNguoiDung AS maNguoiDung,
      COALESCE(NULLIF(nd.TenHienThi, N''), nd.TenTaiKhoan) AS ten,
      ISNULL(xh.DiemSo, 0) AS diem,
      nd.AnhDaiDien AS anhDaiDien,
      cb.TenCapBac AS tenCapBac
    FROM XepHangChuDe xh
    INNER JOIN ChuDe cd
      ON xh.MaChuDe = cd.MaChuDe
    INNER JOIN NguoiDung nd
      ON xh.MaNguoiDung = nd.MaNguoiDung
    LEFT JOIN CapBac cb
      ON ISNULL(xh.MaCapBac, nd.MaCapBac) = cb.MaCapBac
    WHERE xh.MaChuDe = @maChuDe
      AND ISNULL(cd.TrangThai, 0) = 0
      AND ISNULL(nd.DaXoa, 0) = 0
      AND ISNULL(nd.QuyenTruyCap, N'User') <> N'Admin'
    ORDER BY ISNULL(xh.DiemSo, 0) DESC, xh.MaXepHang ASC
  `);

  return result.recordset;
}

module.exports = { layDanhMuc, layBangXepHang };