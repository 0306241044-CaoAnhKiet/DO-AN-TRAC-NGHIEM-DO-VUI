
const { poolPromise } = require('../config/database');

// GET: Lấy số liệu tổng quan trang chủ
exports.getTongQuan = async (req, res) => {
    try {
        const pool = await poolPromise;

        const result = await pool.request().query(`
      SELECT
        (
          SELECT COUNT(*)
          FROM NguoiDung
          WHERE ISNULL(DaXoa, 0) = 0
        ) AS TongSoTaiKhoan,

        (
          SELECT COUNT(*)
          FROM ChuDe
        ) AS TongSoChuDe,

        (
          SELECT COUNT(*)
          FROM CauHoi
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
