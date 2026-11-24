const { sql, connectDB } = require('../config/database');

// =========================
// LẤY DANH SÁCH CẤP BẬC
// =========================
async function layDanhSachCapBac() {
    const pool = await connectDB();

    const result = await pool.request().query(`
    SELECT MaCapBac, TenCapBac, DiemYeuCau
    FROM dbo.CapBac
    ORDER BY DiemYeuCau DESC, MaCapBac DESC;
  `);

    return result.recordset;
}

// =========================
// THÊM CẤP BẬC
// =========================
async function themCapBac({ tenCapBac, diemYeuCau }) {
    const pool = await connectDB();
    const request = pool.request();

    request.input('TenCapBac', sql.NVarChar(50), tenCapBac);
    request.input('DiemYeuCau', sql.Int, diemYeuCau);

    const result = await request.query(`
    IF EXISTS (
      SELECT 1
      FROM dbo.CapBac
      WHERE TenCapBac = @TenCapBac
    )
      THROW 50001, N'Tên cấp bậc đã tồn tại.', 1;

    IF EXISTS (
      SELECT 1
      FROM dbo.CapBac
      WHERE DiemYeuCau = @DiemYeuCau
    )
      THROW 50002, N'Mốc điểm này đã được sử dụng.', 1;

    INSERT INTO dbo.CapBac (
      TenCapBac,
      DiemYeuCau
    )
    OUTPUT
      INSERTED.MaCapBac,
      INSERTED.TenCapBac,
      INSERTED.DiemYeuCau
    VALUES (
      @TenCapBac,
      @DiemYeuCau
    );
  `);

    return result.recordset[0];
}

// =========================
// SỬA CẤP BẬC
// =========================

async function suaCapBac(id, { tenCapBac, diemYeuCau }) {
    const pool = await connectDB();
    const transaction = new sql.Transaction(pool);

    await transaction.begin();

    try {
        const request = new sql.Request(transaction);

        request.input('MaCapBac', sql.Int, id);
        request.input('TenCapBac', sql.NVarChar(50), tenCapBac);
        request.input('DiemYeuCau', sql.Int, diemYeuCau);

        const result = await request.query(`
      -- Kiểm tra cấp bậc có tồn tại
      IF NOT EXISTS (
        SELECT 1
        FROM dbo.CapBac
        WHERE MaCapBac = @MaCapBac
      )
        THROW 50003, N'Không tìm thấy cấp bậc.', 1;

      -- Kiểm tra trùng tên
      IF EXISTS (
        SELECT 1
        FROM dbo.CapBac
        WHERE TenCapBac = @TenCapBac
          AND MaCapBac <> @MaCapBac
      )
        THROW 50001, N'Tên cấp bậc đã tồn tại.', 1;

      -- Kiểm tra trùng mốc điểm
      IF EXISTS (
        SELECT 1
        FROM dbo.CapBac
        WHERE DiemYeuCau = @DiemYeuCau
          AND MaCapBac <> @MaCapBac
      )
        THROW 50002, N'Mốc điểm này đã được sử dụng.', 1;

      -- Cập nhật cấp bậc
      UPDATE dbo.CapBac
      SET
        TenCapBac = @TenCapBac,
        DiemYeuCau = @DiemYeuCau
      WHERE MaCapBac = @MaCapBac;

      -- Xét lại cấp bậc cho tất cả người dùng không phải Admin
      UPDATE nd
      SET nd.MaCapBac = COALESCE(
        (
          SELECT TOP 1 cb.MaCapBac
          FROM dbo.CapBac cb
          WHERE cb.DiemYeuCau <= ISNULL(nd.DiemSo, 0)
          ORDER BY cb.DiemYeuCau DESC, cb.MaCapBac DESC
        ),
        (
          SELECT TOP 1 cb.MaCapBac
          FROM dbo.CapBac cb
          ORDER BY cb.DiemYeuCau ASC, cb.MaCapBac ASC
        )
      )
      FROM dbo.NguoiDung nd
      WHERE nd.QuyenTruyCap <> N'Admin';

      -- Trả về cấp bậc vừa cập nhật
      SELECT
        MaCapBac,
        TenCapBac,
        DiemYeuCau
      FROM dbo.CapBac
      WHERE MaCapBac = @MaCapBac;
    `);

        await transaction.commit();

        return result.recordset[0];

    } catch (error) {
        await transaction.rollback();
        throw error;
    }
}


// =========================
// XÓA CẤP BẬC
// =========================

async function xoaCapBac(id) {
    const pool = await connectDB();
    const transaction = new sql.Transaction(pool);

    await transaction.begin();

    try {
        const request = new sql.Request(transaction);

        request.input('MaCapBac', sql.Int, id);

        const result = await request.query(`
      -- 1. Kiểm tra cấp bậc có tồn tại
      IF NOT EXISTS (
        SELECT 1
        FROM dbo.CapBac
        WHERE MaCapBac = @MaCapBac
      )
        THROW 50003, N'Không tìm thấy cấp bậc.', 1;

      -- 2. Không cho xóa cấp bậc cuối cùng
      IF NOT EXISTS (
        SELECT 1
        FROM dbo.CapBac
        WHERE MaCapBac <> @MaCapBac
      )
        THROW 50007, N'Không thể xóa cấp bậc cuối cùng.', 1;

      -- 3. Không cho xóa nếu người dùng đang sử dụng
      IF EXISTS (
        SELECT 1
        FROM dbo.NguoiDung
        WHERE MaCapBac = @MaCapBac
      )
        THROW 50004,
          N'Cấp bậc đang được người dùng sử dụng. Hãy chuyển người dùng sang cấp bậc khác trước khi xóa.',
          1;

      -- 4. Cập nhật cấp bậc cho bảng XepHangChuDe
      -- Giữ nguyên điểm và các thông tin xếp hạng khác
      UPDATE xh
      SET xh.MaCapBac = COALESCE(
        (
          SELECT TOP 1 cb.MaCapBac
          FROM dbo.CapBac cb
          WHERE cb.MaCapBac <> @MaCapBac
            AND cb.DiemYeuCau <= ISNULL(xh.DiemSo, 0)
          ORDER BY cb.DiemYeuCau DESC, cb.MaCapBac DESC
        ),
        (
          SELECT TOP 1 cb.MaCapBac
          FROM dbo.CapBac cb
          WHERE cb.MaCapBac <> @MaCapBac
          ORDER BY cb.DiemYeuCau ASC, cb.MaCapBac ASC
        )
      )
      FROM dbo.XepHangChuDe xh
      WHERE xh.MaCapBac = @MaCapBac;

      -- 5. Xóa cấp bậc
      DECLARE @DaXoa TABLE (
        MaCapBac INT
      );

      DELETE FROM dbo.CapBac
      OUTPUT DELETED.MaCapBac
      INTO @DaXoa(MaCapBac)
      WHERE MaCapBac = @MaCapBac;

      IF NOT EXISTS (
        SELECT 1 FROM @DaXoa
      )
        THROW 50003, N'Không tìm thấy cấp bậc.', 1;

      SELECT MaCapBac FROM @DaXoa;
    `);

        await transaction.commit();

        return result.recordset[0];

    } catch (error) {
        await transaction.rollback();
        throw error;
    }
}


// =========================
// LẤY DANH SÁCH NGƯỜI DÙNG
// =========================
async function layDanhSachNguoiDung() {
    const pool = await connectDB();

    const result = await pool.request().query(`
    DECLARE @sql NVARCHAR(MAX) = N'
      SELECT
        nd.MaNguoiDung,
        nd.TenTaiKhoan,
        nd.TenHienThi,
        nd.SDT,
        nd.DiemSo,
        nd.MaCapBac,
        cb.TenCapBac,

        ISNULL(tk.SoLanLamBai, 0) AS SoLanLamBai,
        ISNULL(tk.TongCauDung, 0) AS TongCauDung,
        ISNULL(tk.TongCauSai, 0) AS TongCauSai

      FROM dbo.NguoiDung nd

      LEFT JOIN dbo.CapBac cb
        ON cb.MaCapBac = nd.MaCapBac

      LEFT JOIN (
        SELECT
          MaNguoiDung,
          COUNT(*) AS SoLanLamBai,
          SUM(SoCauDung) AS TongCauDung,
          SUM(SoCauSai) AS TongCauSai
        FROM dbo.BaiLam
        GROUP BY MaNguoiDung
      ) tk
        ON tk.MaNguoiDung = nd.MaNguoiDung

      WHERE nd.QuyenTruyCap <> N''Admin''';

    IF COL_LENGTH('dbo.NguoiDung', 'DaXoa') IS NOT NULL
      SET @sql += N' AND nd.DaXoa = 0';

    SET @sql += N'
      ORDER BY nd.DiemSo DESC, nd.MaNguoiDung DESC';

    EXEC sp_executesql @sql;
  `);

    return result.recordset;
}

// =========================
// CẬP NHẬT ĐIỂM NGƯỜI DÙNG
// =========================
async function capNhatDiemNguoiDung(maNguoiDung, diemSo) {
    const pool = await connectDB();
    const transaction = new sql.Transaction(pool);

    await transaction.begin();

    try {
        const request = new sql.Request(transaction);

        request.input('MaNguoiDung', sql.Int, maNguoiDung);
        request.input('DiemSo', sql.Int, diemSo);

        const result = await request.query(`
      IF NOT EXISTS (
        SELECT 1
        FROM dbo.NguoiDung
        WHERE MaNguoiDung = @MaNguoiDung
          AND QuyenTruyCap <> N'Admin'
      )
        THROW 50005,
          N'Không tìm thấy người dùng hoặc tài khoản không được phép chỉnh điểm.',
          1;

      DECLARE @MaCapBac INT;

      -- Tìm cấp bậc phù hợp với điểm hiện tại
      SELECT TOP 1
        @MaCapBac = MaCapBac
      FROM dbo.CapBac
      WHERE DiemYeuCau <= @DiemSo
      ORDER BY DiemYeuCau DESC, MaCapBac DESC;

      -- Nếu chưa tìm được thì lấy cấp bậc thấp nhất
      IF @MaCapBac IS NULL
        SELECT TOP 1
          @MaCapBac = MaCapBac
        FROM dbo.CapBac
        ORDER BY DiemYeuCau ASC, MaCapBac ASC;

      -- Cập nhật điểm và cấp bậc
      UPDATE dbo.NguoiDung
      SET
        DiemSo = @DiemSo,
        MaCapBac = @MaCapBac
      WHERE MaNguoiDung = @MaNguoiDung;

      -- Trả về thông tin người dùng
      SELECT
        nd.MaNguoiDung,
        nd.TenTaiKhoan,
        nd.TenHienThi,
        nd.SDT,
        nd.DiemSo,
        nd.MaCapBac,
        cb.TenCapBac

      FROM dbo.NguoiDung nd

      LEFT JOIN dbo.CapBac cb
        ON cb.MaCapBac = nd.MaCapBac

      WHERE nd.MaNguoiDung = @MaNguoiDung;
    `);

        await transaction.commit();

        return result.recordset[0];

    } catch (error) {
        await transaction.rollback();
        throw error;
    }
}

// =========================
// RESET MÙA MỚI
// =========================
async function resetMuaMoi() {
    const pool = await connectDB();
    const transaction = new sql.Transaction(pool);

    await transaction.begin();

    try {
        const request = new sql.Request(transaction);

        const result = await request.query(`
      DECLARE @MaCapBacThapNhat INT;
      DECLARE @SoNguoiDungDaReset INT;

      SELECT TOP 1
        @MaCapBacThapNhat = MaCapBac
      FROM dbo.CapBac
      ORDER BY DiemYeuCau ASC, MaCapBac ASC;

      IF @MaCapBacThapNhat IS NULL
        THROW 50006,
          N'Chưa có cấp bậc nào. Hãy tạo cấp bậc trước khi reset.',
          1;

      -- 1. Reset điểm cấp bậc trong bảng NguoiDung (trừ Admin)
      UPDATE dbo.NguoiDung
      SET
        DiemSo = 0,
        MaCapBac = @MaCapBacThapNhat
      WHERE QuyenTruyCap <> N'Admin';

      SET @SoNguoiDungDaReset = @@ROWCOUNT;

      -- 2. Reset điểm từng chủ đề trong bảng XepHangChuDe (trừ Admin)
      UPDATE xh
      SET
        xh.DiemSo = 0,
        xh.MaCapBac = @MaCapBacThapNhat
      FROM dbo.XepHangChuDe xh
      INNER JOIN dbo.NguoiDung nd
        ON nd.MaNguoiDung = xh.MaNguoiDung
      WHERE nd.QuyenTruyCap <> N'Admin';

      SELECT @SoNguoiDungDaReset AS SoNguoiDungDaReset;
    `);

        await transaction.commit();

        return result.recordset[0].SoNguoiDungDaReset;

    } catch (error) {
        await transaction.rollback();
        throw error;
    }
}

// =========================
// EXPORT
// =========================
module.exports = {
    layDanhSachCapBac,
    themCapBac,
    suaCapBac,
    xoaCapBac,
    layDanhSachNguoiDung,
    capNhatDiemNguoiDung,
    resetMuaMoi
};