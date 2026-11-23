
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

                    -- Tính lại điểm thay đổi của từng trận
                    CASE
                        WHEN ISNULL(kq.SoCauChuaLam, 0) > 0
                        THEN -ISNULL(kq.SoCauChuaLam, 0)

                        WHEN ISNULL(kq.SoCauDung, bl.SoCauDung)
                           > ISNULL(kq.SoCauSai, bl.SoCauSai)
                        THEN ISNULL(kq.SoCauDung, bl.SoCauDung)

                        WHEN ISNULL(kq.SoCauDung, bl.SoCauDung)
                           < ISNULL(kq.SoCauSai, bl.SoCauSai)
                        THEN -ISNULL(kq.SoCauSai, bl.SoCauSai)

                        ELSE 0
                    END AS DiemElo,

                    CASE
                        WHEN ISNULL(kq.SoCauChuaLam, 0) = 0
                         AND ISNULL(kq.SoCauDung, bl.SoCauDung)
                           > ISNULL(kq.SoCauSai, bl.SoCauSai)
                        THEN 1
                        ELSE 0
                    END AS ChienThang,

                    bl.ThoiGianBatDau,
                    bl.ThoiGianKetThuc

                FROM BaiLam bl

                LEFT JOIN ChuDe cd
                    ON bl.MaChuDe = cd.MaChuDe

                OUTER APPLY (
                    SELECT
                        SUM(
                            CASE
                                WHEN ls.MaDapAnDaChon IS NULL
                                THEN 1 ELSE 0
                            END
                        ) AS SoCauChuaLam,

                        SUM(
                            CASE
                                WHEN ls.TrangThaiDungSai = 1
                                THEN 1 ELSE 0
                            END
                        ) AS SoCauDung,

                        SUM(
                            CASE
                                WHEN ls.MaDapAnDaChon IS NOT NULL
                                 AND ISNULL(ls.TrangThaiDungSai, 0) = 0
                                THEN 1 ELSE 0
                            END
                        ) AS SoCauSai

                    FROM ChiTietLamBai ct

                    LEFT JOIN LichSuTraLoi ls
                        ON ls.MaBaiLam = ct.MaBaiLam
                        AND ls.MaCauHoi = ct.MaCauHoi

                    WHERE ct.MaBaiLam = bl.MaBaiLam
                ) kq

                WHERE bl.MaNguoiDung = @MaNguoiDung

                ORDER BY
                    bl.ThoiGianKetThuc DESC,
                    bl.MaBaiLam DESC
            `);

    return result.recordset;
  }
}

module.exports = LichSuTraLoiModel;
