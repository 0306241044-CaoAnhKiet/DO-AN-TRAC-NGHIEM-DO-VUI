const { sql, poolPromise } = require('../config/database');

async function layDanhSachCapBac() {
  const pool = await poolPromise;
  const result = await pool.request().query(`
    SELECT MaCapBac, TenCapBac, DiemYeuCau, IconKey
    FROM dbo.CapBac
    ORDER BY DiemYeuCau DESC, MaCapBac DESC;
  `);
  return result.recordset;
}

async function themCapBac({ tenCapBac, diemYeuCau, iconKey }) {
  const pool = await poolPromise;
  const request = pool.request();
  request.input('TenCapBac', sql.NVarChar(50), tenCapBac);
  request.input('DiemYeuCau', sql.Int, diemYeuCau);
  request.input('IconKey', sql.NVarChar(100), iconKey);
  const result = await request.query(`
    IF EXISTS (SELECT 1 FROM dbo.CapBac WHERE TenCapBac = @TenCapBac)
      THROW 50001, N'Tên cấp bậc đã tồn tại.', 1;
    IF EXISTS (SELECT 1 FROM dbo.CapBac WHERE DiemYeuCau = @DiemYeuCau)
      THROW 50002, N'Mốc điểm này đã được sử dụng.', 1;
    INSERT INTO dbo.CapBac(TenCapBac, DiemYeuCau, IconKey)
    OUTPUT INSERTED.MaCapBac, INSERTED.TenCapBac,
           INSERTED.DiemYeuCau, INSERTED.IconKey
    VALUES(@TenCapBac, @DiemYeuCau, @IconKey);
  `);
  return result.recordset[0];
}

async function suaCapBac(id, { tenCapBac, diemYeuCau, iconKey }) {
  const pool = await poolPromise;
  const request = pool.request();
  request.input('MaCapBac', sql.Int, id);
  request.input('TenCapBac', sql.NVarChar(50), tenCapBac);
  request.input('DiemYeuCau', sql.Int, diemYeuCau);
  request.input('IconKey', sql.NVarChar(100), iconKey);
  const result = await request.query(`
    IF NOT EXISTS (SELECT 1 FROM dbo.CapBac WHERE MaCapBac = @MaCapBac)
      THROW 50003, N'Không tìm thấy cấp bậc.', 1;
    IF EXISTS (SELECT 1 FROM dbo.CapBac WHERE TenCapBac = @TenCapBac AND MaCapBac <> @MaCapBac)
      THROW 50001, N'Tên cấp bậc đã tồn tại.', 1;
    IF EXISTS (SELECT 1 FROM dbo.CapBac WHERE DiemYeuCau = @DiemYeuCau AND MaCapBac <> @MaCapBac)
      THROW 50002, N'Mốc điểm này đã được sử dụng.', 1;
    UPDATE dbo.CapBac
    SET TenCapBac = @TenCapBac, DiemYeuCau = @DiemYeuCau, IconKey = @IconKey
    OUTPUT INSERTED.MaCapBac, INSERTED.TenCapBac,
           INSERTED.DiemYeuCau, INSERTED.IconKey
    WHERE MaCapBac = @MaCapBac;
  `);
  return result.recordset[0];
}


async function xoaCapBac(id) {
  const pool = await poolPromise;
  const request = pool.request();

  request.input('MaCapBac', sql.Int, id);

  const result = await request.query(`
    -- Kiểm tra cấp bậc có đang được người dùng sử dụng không
    IF EXISTS (
      SELECT 1
      FROM dbo.NguoiDung
      WHERE MaCapBac = @MaCapBac
    )
      THROW 50004,
        N'Cấp bậc đang được người dùng sử dụng. Hãy chuyển người dùng sang cấp bậc khác trước khi xóa.',
        1;

    -- Lưu mã cấp bậc thực sự được xóa
    DECLARE @DaXoa TABLE (
      MaCapBac INT
    );

    DELETE FROM dbo.CapBac
    OUTPUT DELETED.MaCapBac INTO @DaXoa(MaCapBac)
    WHERE MaCapBac = @MaCapBac;

    -- Kiểm tra kết quả xóa
    IF NOT EXISTS (SELECT 1 FROM @DaXoa)
      THROW 50003, N'Không tìm thấy cấp bậc.', 1;

    SELECT MaCapBac FROM @DaXoa;
  `);

  return result.recordset[0];
}


async function layDanhSachNguoiDung() {
  const pool = await poolPromise;
  const result = await pool.request().query(`
    DECLARE @sql NVARCHAR(MAX) = N'
      SELECT nd.MaNguoiDung, nd.TenTaiKhoan, nd.TenHienThi, nd.SDT,
             nd.DiemSo, nd.MaCapBac, cb.TenCapBac, cb.IconKey,
             ISNULL(tk.SoLanLamBai, 0) AS SoLanLamBai,
             ISNULL(tk.TongCauDung, 0) AS TongCauDung,
             ISNULL(tk.TongCauSai, 0) AS TongCauSai
      FROM dbo.NguoiDung nd
      LEFT JOIN dbo.CapBac cb ON cb.MaCapBac = nd.MaCapBac
      LEFT JOIN (
        SELECT MaNguoiDung, COUNT(*) AS SoLanLamBai,
               SUM(SoCauDung) AS TongCauDung, SUM(SoCauSai) AS TongCauSai
        FROM dbo.BaiLam GROUP BY MaNguoiDung
      ) tk ON tk.MaNguoiDung = nd.MaNguoiDung
      WHERE nd.QuyenTruyCap <> N''Admin''';
    IF COL_LENGTH('dbo.NguoiDung', 'DaXoa') IS NOT NULL
      SET @sql += N' AND nd.DaXoa = 0';
    SET @sql += N' ORDER BY nd.DiemSo DESC, nd.MaNguoiDung DESC';
    EXEC sp_executesql @sql;
  `);
  return result.recordset;
}

async function capNhatDiemNguoiDung(maNguoiDung, diemSo) {
  const pool = await poolPromise;
  const transaction = new sql.Transaction(pool);
  await transaction.begin();
  try {
    const request = new sql.Request(transaction);
    request.input('MaNguoiDung', sql.Int, maNguoiDung);
    request.input('DiemSo', sql.Int, diemSo);
    const result = await request.query(`
      IF NOT EXISTS (SELECT 1 FROM dbo.NguoiDung WHERE MaNguoiDung = @MaNguoiDung AND QuyenTruyCap <> N'Admin')
        THROW 50005, N'Không tìm thấy người dùng hoặc tài khoản không được phép chỉnh điểm.', 1;
      DECLARE @MaCapBac INT;
      SELECT TOP 1 @MaCapBac = MaCapBac FROM dbo.CapBac
      WHERE DiemYeuCau <= @DiemSo ORDER BY DiemYeuCau DESC, MaCapBac DESC;
      IF @MaCapBac IS NULL
        SELECT TOP 1 @MaCapBac = MaCapBac FROM dbo.CapBac ORDER BY DiemYeuCau ASC, MaCapBac ASC;
      UPDATE dbo.NguoiDung SET DiemSo = @DiemSo, MaCapBac = @MaCapBac
      WHERE MaNguoiDung = @MaNguoiDung;
      SELECT nd.MaNguoiDung, nd.TenTaiKhoan, nd.TenHienThi, nd.SDT,
             nd.DiemSo, nd.MaCapBac, cb.TenCapBac, cb.IconKey
      FROM dbo.NguoiDung nd LEFT JOIN dbo.CapBac cb ON cb.MaCapBac = nd.MaCapBac
      WHERE nd.MaNguoiDung = @MaNguoiDung;
    `);
    await transaction.commit();
    return result.recordset[0];
  } catch (error) {
    await transaction.rollback();
    throw error;
  }
}

async function resetMuaMoi() {
  const pool = await poolPromise;
  const transaction = new sql.Transaction(pool);
  await transaction.begin();
  try {
    const request = new sql.Request(transaction);
    const result = await request.query(`
      DECLARE @MaCapBacThapNhat INT;
      SELECT TOP 1 @MaCapBacThapNhat = MaCapBac
      FROM dbo.CapBac ORDER BY DiemYeuCau ASC, MaCapBac ASC;
      IF @MaCapBacThapNhat IS NULL
        THROW 50006, N'Chưa có cấp bậc nào. Hãy tạo cấp bậc trước khi reset.', 1;
      UPDATE dbo.NguoiDung
      SET DiemSo = 0, MaCapBac = @MaCapBacThapNhat
      WHERE QuyenTruyCap <> N'Admin';
      SELECT @@ROWCOUNT AS SoNguoiDungDaReset;
    `);
    await transaction.commit();
    return result.recordset[0].SoNguoiDungDaReset;
  } catch (error) {
    await transaction.rollback();
    throw error;
  }
}

module.exports = {
  layDanhSachCapBac, themCapBac, suaCapBac, xoaCapBac,
  layDanhSachNguoiDung, capNhatDiemNguoiDung, resetMuaMoi,
};
