const { sql, poolPromise } = require('../config/db');

// Lấy danh sách chủ đề 100% từ bảng ChuDe (không có "Tất cả")
async function layDanhMuc() {
  const pool = await poolPromise;
  const result = await pool.request().query(`
    SELECT MaChuDe AS maChuDe, TenChuDe AS tenChuDe
    FROM ChuDe
    ORDER BY MaChuDe ASC
  `);
  return result.recordset;
}

// Lấy bảng xếp hạng 100% từ bảng XepHangChuDe theo từng chủ đề
async function layBangXepHang(maChuDe) {
  const pool = await poolPromise;
  const request = pool.request();
  request.input('maChuDe', sql.Int, maChuDe);

  const result = await request.query(`
    SELECT TOP 50
      ROW_NUMBER() OVER (ORDER BY xh.DiemSo DESC, nd.MaNguoiDung ASC) AS hang,
      nd.MaNguoiDung AS maNguoiDung,
      COALESCE(NULLIF(nd.TenHienThi, N''), nd.TenTaiKhoan) AS ten,
      xh.DiemSo AS diem,
      nd.AnhDaiDien AS anhDaiDien,
      cb.TenCapBac AS tenCapBac
    FROM XepHangChuDe xh
    INNER JOIN NguoiDung nd ON xh.MaNguoiDung = nd.MaNguoiDung
    LEFT JOIN CapBac cb ON xh.MaCapBac = cb.MaCapBac
    WHERE xh.MaChuDe = @maChuDe
      AND nd.QuyenTruyCap = N'User'
      AND ISNULL(nd.DaXoa, 0) = 0
    ORDER BY xh.DiemSo DESC, nd.MaNguoiDung ASC
  `);
  return result.recordset;
}

module.exports = { layDanhMuc, layBangXepHang };