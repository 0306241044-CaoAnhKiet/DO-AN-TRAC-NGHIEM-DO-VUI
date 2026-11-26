const { connectDB } = require('../config/database');

// GET: Lấy số liệu tổng quan trang chủ.
// Chỉ thống kê chủ đề/câu hỏi đang sử dụng (TrangThai = 0).
exports.getTongQuan = async (req, res) => {
    try {
        const pool = await connectDB();

        const result = await pool.request().query(`
            SELECT
                (
                    SELECT COUNT(*)
                    FROM dbo.NguoiDung
                    WHERE ISNULL(DaXoa, 0) = 0
                ) AS TongSoTaiKhoan,

                (
                    SELECT COUNT(*)
                    FROM dbo.ChuDe
                    WHERE TrangThai = 0
                ) AS TongSoChuDe,

                (
                    SELECT COUNT(*)
                    FROM dbo.CauHoi ch
                    INNER JOIN dbo.ChuDe cd
                        ON cd.MaChuDe = ch.MaChuDe
                    WHERE ch.TrangThai = 0
                      AND cd.TrangThai = 0
                ) AS TongSoCauHoi;
        `);

        const data = result.recordset[0];

        return res.status(200).json({
            success: true,
            message: 'Lấy dữ liệu tổng quan thành công.',
            data: {
                tongSoTaiKhoan: data.TongSoTaiKhoan,
                tongSoChuDe: data.TongSoChuDe,
                tongSoCauHoi: data.TongSoCauHoi,
            },
        });
    } catch (error) {
        console.error('Lỗi lấy dữ liệu tổng quan:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể lấy dữ liệu tổng quan.',
            error: error.message,
        });
    }
};
