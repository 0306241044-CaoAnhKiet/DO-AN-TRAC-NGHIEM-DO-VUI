
const { sql, poolPromise } = require('../config/database');

// Lấy MaNguoiDung của tài khoản admin mặc định
async function layMaAdmin() {
    const pool = await poolPromise;

    const result = await pool.request().query(`
        SELECT TOP 1 MaNguoiDung
        FROM NguoiDung
        WHERE TenTaiKhoan = N'admin'
          AND QuyenTruyCap = N'Admin'
          AND ISNULL(DaXoa, 0) = 0
        ORDER BY MaNguoiDung
    `);

    if (result.recordset.length === 0) {
        throw new Error('Không tìm thấy tài khoản admin.');
    }

    return result.recordset[0].MaNguoiDung;
}

// Lấy cài đặt hiện tại, nếu chưa có thì tạo mặc định là Sáng
async function layCaiDat() {
    const pool = await poolPromise;
    const maNguoiDung = await layMaAdmin();

    const result = await pool.request()
        .input('MaNguoiDung', sql.Int, maNguoiDung)
        .query(`
            IF NOT EXISTS (
                SELECT 1
                FROM CaiDat
                WHERE MaNguoiDung = @MaNguoiDung
            )
            BEGIN
                INSERT INTO CaiDat (MaNguoiDung, GiaoDien)
                VALUES (@MaNguoiDung, N'Sáng');
            END;

            SELECT MaCaiDat, MaNguoiDung, GiaoDien
            FROM CaiDat
            WHERE MaNguoiDung = @MaNguoiDung;
        `);

    return result.recordset[0];
}

// Cập nhật giao diện Sáng / Tối
async function capNhatGiaoDien(giaoDien) {
    const pool = await poolPromise;
    const maNguoiDung = await layMaAdmin();

    // Đảm bảo tài khoản admin đã có bản ghi cài đặt
    await pool.request()
        .input('MaNguoiDung', sql.Int, maNguoiDung)
        .query(`
            IF NOT EXISTS (
                SELECT 1
                FROM CaiDat
                WHERE MaNguoiDung = @MaNguoiDung
            )
            BEGIN
                INSERT INTO CaiDat (MaNguoiDung, GiaoDien)
                VALUES (@MaNguoiDung, N'Sáng');
            END;
        `);

    const result = await pool.request()
        .input('MaNguoiDung', sql.Int, maNguoiDung)
        .input('GiaoDien', sql.NVarChar(20), giaoDien)
        .query(`
            UPDATE CaiDat
            SET GiaoDien = @GiaoDien
            WHERE MaNguoiDung = @MaNguoiDung;

            SELECT MaCaiDat, MaNguoiDung, GiaoDien
            FROM CaiDat
            WHERE MaNguoiDung = @MaNguoiDung;
        `);

    return result.recordset[0];
}

module.exports = {
    layCaiDat,
    capNhatGiaoDien
};
