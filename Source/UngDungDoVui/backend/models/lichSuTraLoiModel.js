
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

                    (
                        bl.SoCauDung + bl.SoCauSai
                    ) AS TongSoCau,

                    bl.TongDiem,

                    -- TỔNG ĐIỂM TÍCH LŨY CỦA CHỦ ĐỀ LẤY TỪ SQL
                    ISNULL(xh.DiemSo, 0) AS TongDiemChuDe,

                    CASE
                        WHEN bl.SoCauDung > bl.SoCauSai
                        THEN bl.SoCauDung

                        WHEN bl.SoCauDung < bl.SoCauSai
                        THEN -bl.SoCauSai

                        ELSE 0
                    END AS DiemElo,

                    CASE
                        WHEN bl.SoCauDung > bl.SoCauSai
                        THEN 1
                        ELSE 0
                    END AS ChienThang,

                    bl.ThoiGianBatDau,
                    bl.ThoiGianKetThuc

                FROM BaiLam bl

                LEFT JOIN ChuDe cd
                    ON bl.MaChuDe = cd.MaChuDe

                LEFT JOIN XepHangChuDe xh
                    ON bl.MaNguoiDung = xh.MaNguoiDung
                    AND bl.MaChuDe = xh.MaChuDe

                WHERE bl.MaNguoiDung = @MaNguoiDung

                ORDER BY
                    bl.ThoiGianKetThuc DESC,
                    bl.MaBaiLam DESC
            `);

        return result.recordset;
    }
}

module.exports = LichSuTraLoiModel;
