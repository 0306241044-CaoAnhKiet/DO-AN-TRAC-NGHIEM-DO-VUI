
const { sql, connectDB } = require('../config/database');
const bcrypt = require('bcryptjs');
const NguoiDungModel = require('../models/nguoiDungModel');

// Tự mở khóa những tài khoản đã hết hạn khóa tạm thời.
async function capNhatTaiKhoanHetHan(pool) {
    await pool.request().query(`
        UPDATE NguoiDung
        SET TrangThai = 1,
            ThoiGianKhoaDen = NULL
        WHERE TrangThai = 0
          AND ThoiGianKhoaDen IS NOT NULL
          AND ThoiGianKhoaDen <= SYSDATETIME()
          AND ISNULL(DaXoa, 0) = 0
    `);
}

// Điều kiện tìm kiếm và lọc trạng thái dùng chung.
function taoDieuKien(request, search, status) {
    let dieuKien = `
    WHERE ISNULL(nd.DaXoa, 0) = 0
      AND LOWER(LTRIM(RTRIM(
          CONVERT(NVARCHAR(50), nd.QuyenTruyCap)
      ))) NOT IN ('Admin', 'quantri', N'quản trị')
`;

    if (search && search.trim() !== '') {
        dieuKien += `
            AND (
                nd.TenHienThi LIKE @TuKhoa
                OR nd.TenTaiKhoan LIKE @TuKhoa
                OR nd.SDT LIKE @TuKhoa
                OR CAST(nd.MaNguoiDung AS NVARCHAR(20)) LIKE @TuKhoa
            )
        `;

        request.input('TuKhoa', sql.NVarChar(150), `%${search.trim()}%`);
    }

    if (status === 'active') {
        dieuKien += ' AND nd.TrangThai = 1';
    } else if (status === 'locked') {
        dieuKien += ' AND nd.TrangThai = 0';
    }

    return dieuKien;
}

// Lấy danh sách tài khoản có phân trang.
async function getDanhSach({ page = 1, limit = 20, search = '', status = 'all' }) {
    const pool = await connectDB();

    await capNhatTaiKhoanHetHan(pool);

    page = Math.max(1, parseInt(page, 10) || 1);
    limit = Math.min(100, Math.max(1, parseInt(limit, 10) || 20));

    const offset = (page - 1) * limit;

    const requestDem = pool.request();
    const dieuKienDem = taoDieuKien(requestDem, search, status);

    const ketQuaDem = await requestDem.query(`
        SELECT COUNT(*) AS TongSo
        FROM NguoiDung nd
        ${dieuKienDem}
    `);

    const total = ketQuaDem.recordset[0].TongSo;

    const requestDanhSach = pool.request();
    const dieuKienDanhSach = taoDieuKien(requestDanhSach, search, status);

    requestDanhSach.input('Offset', sql.Int, offset);
    requestDanhSach.input('Limit', sql.Int, limit);

    const ketQua = await requestDanhSach.query(`
        SELECT
            nd.MaNguoiDung,
            nd.TenTaiKhoan,
            nd.TenHienThi,
            nd.SDT,
            nd.AnhDaiDien,
            nd.DiemSo,
            nd.MaCapBac,
            nd.TrangThai,
            nd.ThoiGianKhoaDen,

            cb.TenCapBac,
            cb.DiemYeuCau,

            ISNULL(bl.SoBaiDaLam, 0) AS SoBaiDaLam,
            ISNULL(bl.SoCauDung, 0) AS SoCauDung,
            ISNULL(bl.SoCauSai, 0) AS SoCauSai

        FROM NguoiDung nd

        LEFT JOIN CapBac cb
            ON nd.MaCapBac = cb.MaCapBac

        LEFT JOIN (
            SELECT
                MaNguoiDung,
                COUNT(*) AS SoBaiDaLam,
                SUM(ISNULL(SoCauDung, 0)) AS SoCauDung,
                SUM(ISNULL(SoCauSai, 0)) AS SoCauSai
            FROM BaiLam
            GROUP BY MaNguoiDung
        ) bl
            ON nd.MaNguoiDung = bl.MaNguoiDung

        ${dieuKienDanhSach}

        ORDER BY nd.MaNguoiDung DESC
        OFFSET @Offset ROWS
        FETCH NEXT @Limit ROWS ONLY
    `);

    return {
        items: ketQua.recordset,
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit)
    };
}

// Thống kê tổng số tài khoản, đang hoạt động và bị khóa.
async function getThongKe() {
    const pool = await connectDB();

    await capNhatTaiKhoanHetHan(pool);

    const result = await pool.request().query(`
        SELECT
            COUNT(*) AS TongSo,
            SUM(CASE WHEN TrangThai = 1 THEN 1 ELSE 0 END) AS DangHoatDong,
            SUM(CASE WHEN TrangThai = 0 THEN 1 ELSE 0 END) AS DangBiKhoa
        FROM NguoiDung
        WHERE ISNULL(DaXoa, 0) = 0
    `);

    const row = result.recordset[0];

    return {
        total: row.TongSo || 0,
        active: row.DangHoatDong || 0,
        locked: row.DangBiKhoa || 0
    };
}

// Khóa tài khoản: 7 ngày, 30 ngày hoặc vĩnh viễn.
// soNgay = null nghĩa là khóa vĩnh viễn.
async function khoaTaiKhoan(maNguoiDung, soNgay) {
    const pool = await connectDB();

    const request = pool.request();
    request.input('MaNguoiDung', sql.Int, maNguoiDung);
    request.input('SoNgay', sql.Int, soNgay);

    const result = await request.query(`
        UPDATE NguoiDung
        SET
            TrangThai = 0,
            ThoiGianKhoaDen =
                CASE
                    WHEN @SoNgay IS NULL THEN NULL
                    ELSE DATEADD(DAY, @SoNgay, SYSDATETIME())
                END
        WHERE MaNguoiDung = @MaNguoiDung
          AND ISNULL(DaXoa, 0) = 0
    `);

    return result.rowsAffected[0] > 0;
}

// Mở khóa tài khoản.
async function moKhoaTaiKhoan(maNguoiDung) {
    const pool = await connectDB();

    const result = await pool.request()
        .input('MaNguoiDung', sql.Int, maNguoiDung)
        .query(`
            UPDATE NguoiDung
            SET TrangThai = 1,
                ThoiGianKhoaDen = NULL
            WHERE MaNguoiDung = @MaNguoiDung
              AND ISNULL(DaXoa, 0) = 0
        `);

    return result.rowsAffected[0] > 0;
}

// Xóa mềm: không xóa NguoiDung và không xóa BaiLam.
async function xoaMemTaiKhoan(maNguoiDung) {
    const pool = await connectDB();

    const result = await pool.request()
        .input('MaNguoiDung', sql.Int, maNguoiDung)
        .query(`
            UPDATE NguoiDung
            SET DaXoa = 1,
                ThoiGianXoa = SYSDATETIME()
            WHERE MaNguoiDung = @MaNguoiDung
              AND ISNULL(DaXoa, 0) = 0
        `);

    return result.rowsAffected[0] > 0;
}

// Đổi mật khẩu người dùng
async function doiMatKhau(maNguoiDung, matKhauCu, matKhauMoi) {
    const nguoiDung = await NguoiDungModel.timNguoiDungTheoMa(maNguoiDung);

    if (!nguoiDung || nguoiDung.TrangThai !== true ||
        nguoiDung.DaXoa === true) {
        throw new Error('Tài khoản không tồn tại hoặc đã bị khóa!');
    }

    const dungMatKhau = await bcrypt.compare(
        matKhauCu,
        nguoiDung.MatKhau
    );

    if (!dungMatKhau) {
        throw new Error('Mật khẩu hiện tại không chính xác!');
    }

    const matKhauDaMaHoa = await bcrypt.hash(matKhauMoi, 10);

    await NguoiDungModel.capNhatMatKhau(
        maNguoiDung,
        matKhauDaMaHoa
    );

    return true;
}

module.exports = {
    getDanhSach,
    getThongKe,
    khoaTaiKhoan,
    moKhoaTaiKhoan,
    xoaMemTaiKhoan,
    doiMatKhau
};
