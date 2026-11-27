const { connectDB } = require('../config/database');

// GET /api/tong-quan
// Luôn truy vấn SQL Server để lấy số liệu mới nhất, không dùng dữ liệu cache.
exports.getTongQuan = async (req, res) => {
    res.set({
        'Cache-Control': 'no-store, no-cache, must-revalidate, proxy-revalidate',
        'Pragma': 'no-cache',
        'Expires': '0'
    });

    try {
        const pool = await connectDB();
        const result = await pool.request().query(`
            SELECT
                (SELECT COUNT(*)
                 FROM NguoiDung
                 WHERE ISNULL(DaXoa, 0) = 0) AS TongSoTaiKhoan,

                (SELECT COUNT(*)
                 FROM ChuDe
                 WHERE ISNULL(TrangThai, 0) = 0) AS TongSoChuDe,

                (SELECT COUNT(*)
                 FROM CauHoi ch
                 INNER JOIN ChuDe cd ON cd.MaChuDe = ch.MaChuDe
                 WHERE ISNULL(ch.TrangThai, 0) = 0
                   AND ISNULL(cd.TrangThai, 0) = 0) AS TongSoCauHoi;
        `);

        const data = result.recordset[0];

        return res.status(200).json({
            success: true,
            message: 'Lấy dữ liệu tổng quan thành công.',
            data: {
                tongSoTaiKhoan: Number(data.TongSoTaiKhoan) || 0,
                tongSoChuDe: Number(data.TongSoChuDe) || 0,
                tongSoCauHoi: Number(data.TongSoCauHoi) || 0
            }
        });
    } catch (error) {
        console.error('Lỗi lấy dữ liệu tổng quan:', error);
        return res.status(500).json({
            success: false,
            message: 'Không thể lấy dữ liệu tổng quan.',
            error: error.message
        });
    }
};
