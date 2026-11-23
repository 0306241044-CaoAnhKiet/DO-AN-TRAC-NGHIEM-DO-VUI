
const { sql, connectDB } = require('../config/database');

class LichSuTraLoiModel {

    // LẤY LỊCH SỬ BÀI LÀM CỦA NGƯỜI DÙNG
    static async layLichSuBaiLam(maNguoiDung) {
        const pool = await connectDB();

        const result = await pool.request()
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .query(`
                SELECT
                    bl.MaBaiLam,
                    bl.MaNguoiDung,
                    bl.MaChuDe,
                    cd.TenChuDe,
                    bl.SoCauDung,
                    bl.SoCauSai,
                    (bl.SoCauDung + bl.SoCauSai) AS TongSoCau,
                    bl.TongDiem,
                    bl.ThoiGianBatDau,
                    bl.ThoiGianKetThuc
                FROM BaiLam bl
                LEFT JOIN ChuDe cd
                    ON bl.MaChuDe = cd.MaChuDe
                WHERE bl.MaNguoiDung = @MaNguoiDung
                ORDER BY bl.ThoiGianKetThuc DESC, bl.MaBaiLam DESC
            `);

        return result.recordset;
    }
}

module.exports = LichSuTraLoiModel;
