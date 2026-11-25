const { sql, connectDB } = require('../config/database');

async function capNhatDiemChuDe({
  maNguoiDung,
  maChuDe,
  diemThayDoi,
  soCauDung = 0,
  soCauSai = 0,
  soCauChuaLam = 0,
  thoiGianBatDau = null,
  thoiGianKetThuc = null,
  chiTiet = [],
}) {
  const pool = await connectDB();
  const transaction = new sql.Transaction(pool);
  let daBatDauTransaction = false;

  try {
    await transaction.begin();
    daBatDauTransaction = true;

    const dungHopLe = Math.max(0, parseInt(soCauDung, 10) || 0);
    const saiHopLe = Math.max(0, parseInt(soCauSai, 10) || 0);

    const chuaLamTuChiTiet = Array.isArray(chiTiet)
      ? chiTiet.filter(
        (item) =>
          item.maDapAnDaChon === null ||
          item.maDapAnDaChon === undefined
      ).length
      : 0;

    const chuaLamHopLe = Math.max(
      0,
      parseInt(soCauChuaLam, 10) || chuaLamTuChiTiet || 0
    );

    const soCauDaTraLoi = dungHopLe + saiHopLe;

    // Tính điểm theo kết quả bài làm.
    const biXuThua = chuaLamHopLe > 0;

    let diemCapBacThayDoi = 0;
    let diemChuDeThayDoi = 0;

    if (biXuThua) {
      diemCapBacThayDoi = -5;
      diemChuDeThayDoi = -chuaLamHopLe;
    } else {
      const hieuSo = dungHopLe - saiHopLe;

      if (hieuSo > 0) {
        diemCapBacThayDoi = 5;
        diemChuDeThayDoi = dungHopLe;
      } else if (hieuSo < 0) {
        diemCapBacThayDoi = -5;
        diemChuDeThayDoi = -saiHopLe;
      }
    }

    const tongDiemBaiLam = Math.max(0, diemChuDeThayDoi);

    // Chuẩn hóa thời gian.
    const tgKetThuc = thoiGianKetThuc
      ? new Date(thoiGianKetThuc)
      : new Date();

    const tgKetThucHopLe = Number.isNaN(tgKetThuc.getTime())
      ? new Date()
      : tgKetThuc;

    const tgBatDau = thoiGianBatDau
      ? new Date(thoiGianBatDau)
      : tgKetThucHopLe;

    const tgBatDauHopLe = Number.isNaN(tgBatDau.getTime())
      ? tgKetThucHopLe
      : tgBatDau;

    // 1. Lưu bài làm vào bảng BaiLam.
    const baiLamRes = await new sql.Request(transaction)
      .input('maNguoiDung', sql.Int, maNguoiDung)
      .input('maChuDe', sql.Int, maChuDe)
      .input('soCauDung', sql.Int, dungHopLe)
      .input('soCauSai', sql.Int, saiHopLe)
      .input('tongDiem', sql.Int, tongDiemBaiLam)
      .input('thoiGianBatDau', sql.DateTime2, tgBatDauHopLe)
      .input('thoiGianKetThuc', sql.DateTime2, tgKetThucHopLe)
      .query(`
        INSERT INTO BaiLam (
          MaNguoiDung,
          MaChuDe,
          SoCauDung,
          SoCauSai,
          TongDiem,
          ThoiGianBatDau,
          ThoiGianKetThuc
        )
        OUTPUT INSERTED.MaBaiLam
        VALUES (
          @maNguoiDung,
          @maChuDe,
          @soCauDung,
          @soCauSai,
          @tongDiem,
          @thoiGianBatDau,
          @thoiGianKetThuc
        )
      `);

    const maBaiLam = baiLamRes.recordset[0].MaBaiLam;

    // 2. Lưu chi tiết câu hỏi và lịch sử trả lời.
    if (Array.isArray(chiTiet) && chiTiet.length > 0) {
      const daThemCauHoi = new Set();

      for (let i = 0; i < chiTiet.length; i++) {
        const item = chiTiet[i];

        const maCauHoi = parseInt(item.maCauHoi, 10);

        if (
          Number.isNaN(maCauHoi) ||
          daThemCauHoi.has(maCauHoi)
        ) {
          continue;
        }

        daThemCauHoi.add(maCauHoi);

        const thuTuCau = parseInt(item.thuTuCau, 10) || i + 1;

        const maDapAnRaw =
          item.maDapAnDaChon !== null &&
            item.maDapAnDaChon !== undefined
            ? parseInt(item.maDapAnDaChon, 10)
            : null;

        const maDapAnDaChon = Number.isNaN(maDapAnRaw)
          ? null
          : maDapAnRaw;

        const trangThaiDungSai = Boolean(item.trangThaiDungSai);

        await new sql.Request(transaction)
          .input('maBaiLam', sql.Int, maBaiLam)
          .input('maCauHoi', sql.Int, maCauHoi)
          .input('thuTuCau', sql.Int, thuTuCau)
          .query(`
            INSERT INTO ChiTietLamBai (
              MaBaiLam,
              MaCauHoi,
              ThuTuCau
            )
            VALUES (
              @maBaiLam,
              @maCauHoi,
              @thuTuCau
            )
          `);

        await new sql.Request(transaction)
          .input('maBaiLam', sql.Int, maBaiLam)
          .input('maNguoiDung', sql.Int, maNguoiDung)
          .input('maCauHoi', sql.Int, maCauHoi)
          .input('maDapAnDaChon', sql.Int, maDapAnDaChon)
          .input('trangThaiDungSai', sql.Bit, trangThaiDungSai)
          .input('thoiGianTraLoi', sql.DateTime2, tgKetThucHopLe)
          .query(`
            INSERT INTO LichSuTraLoi (
              MaBaiLam,
              MaNguoiDung,
              MaCauHoi,
              MaDapAnDaChon,
              TrangThaiDungSai,
              ThoiGianTraLoi
            )
            VALUES (
              @maBaiLam,
              @maNguoiDung,
              @maCauHoi,
              @maDapAnDaChon,
              @trangThaiDungSai,
              @thoiGianTraLoi
            )
          `);
      }
    }

    // 3. Cập nhật thống kê người dùng.
    await new sql.Request(transaction)
      .input('maNguoiDung', sql.Int, maNguoiDung)
      .input('soCauDaTraLoi', sql.Int, soCauDaTraLoi)
      .input('soCauDung', sql.Int, dungHopLe)
      .input('soCauSai', sql.Int, saiHopLe)
      .query(`
        IF EXISTS (
          SELECT 1
          FROM ThongKeNguoiDung
          WHERE MaNguoiDung = @maNguoiDung
        )
        BEGIN
          UPDATE ThongKeNguoiDung
          SET
            SoCauDaTraLoi = SoCauDaTraLoi + @soCauDaTraLoi,
            TongCauDung = TongCauDung + @soCauDung,
            TongCauSai = TongCauSai + @soCauSai
          WHERE MaNguoiDung = @maNguoiDung
        END
        ELSE
        BEGIN
          INSERT INTO ThongKeNguoiDung (
            MaNguoiDung,
            SoCauDaTraLoi,
            TongCauDung,
            TongCauSai
          )
          VALUES (
            @maNguoiDung,
            @soCauDaTraLoi,
            @soCauDung,
            @soCauSai
          )
        END
      `);

    // 4. Cập nhật điểm chủ đề.
    const checkRes = await new sql.Request(transaction)
      .input('maNguoiDung', sql.Int, maNguoiDung)
      .input('maChuDe', sql.Int, maChuDe)
      .query(`
        SELECT MaXepHang, DiemSo
        FROM XepHangChuDe
        WHERE MaNguoiDung = @maNguoiDung
          AND MaChuDe = @maChuDe
      `);

    const diemChuDeCu =
      checkRes.recordset.length > 0
        ? Number(checkRes.recordset[0].DiemSo) || 0
        : 0;

    const diemChuDeMoi = Math.max(
      0,
      diemChuDeCu + diemChuDeThayDoi
    );

    const capBacChuDeRes = await new sql.Request(transaction)
      .input('diemMoi', sql.Int, diemChuDeMoi)
      .query(`
        SELECT TOP 1 MaCapBac, TenCapBac
        FROM CapBac
        WHERE DiemYeuCau <= @diemMoi
        ORDER BY DiemYeuCau DESC
      `);

    const maCapBacChuDe =
      capBacChuDeRes.recordset.length > 0
        ? capBacChuDeRes.recordset[0].MaCapBac
        : 1;

    const tenCapBacChuDe =
      capBacChuDeRes.recordset.length > 0
        ? capBacChuDeRes.recordset[0].TenCapBac
        : 'Hạng đồng';

    if (checkRes.recordset.length > 0) {
      await new sql.Request(transaction)
        .input('maNguoiDung', sql.Int, maNguoiDung)
        .input('maChuDe', sql.Int, maChuDe)
        .input('diemMoi', sql.Int, diemChuDeMoi)
        .input('maCapBac', sql.Int, maCapBacChuDe)
        .query(`
          UPDATE XepHangChuDe
          SET
            DiemSo = @diemMoi,
            MaCapBac = @maCapBac
          WHERE MaNguoiDung = @maNguoiDung
            AND MaChuDe = @maChuDe
        `);
    } else {
      await new sql.Request(transaction)
        .input('maNguoiDung', sql.Int, maNguoiDung)
        .input('maChuDe', sql.Int, maChuDe)
        .input('diemMoi', sql.Int, diemChuDeMoi)
        .input('maCapBac', sql.Int, maCapBacChuDe)
        .query(`
          INSERT INTO XepHangChuDe (
            MaNguoiDung,
            MaChuDe,
            DiemSo,
            MaCapBac
          )
          VALUES (
            @maNguoiDung,
            @maChuDe,
            @diemMoi,
            @maCapBac
          )
        `);
    }

    // 5. Cập nhật điểm cấp bậc người dùng.
    const nguoiDungRes = await new sql.Request(transaction)
      .input('maNguoiDung', sql.Int, maNguoiDung)
      .query(`
        SELECT DiemSo
        FROM NguoiDung
        WHERE MaNguoiDung = @maNguoiDung
      `);

    const diemCapBacCu =
      nguoiDungRes.recordset.length > 0
        ? Number(nguoiDungRes.recordset[0].DiemSo) || 0
        : 0;

    const diemCapBacMoi = Math.max(
      0,
      diemCapBacCu + diemCapBacThayDoi
    );

    const capBacTongRes = await new sql.Request(transaction)
      .input('tongDiem', sql.Int, diemCapBacMoi)
      .query(`
        SELECT TOP 1 MaCapBac, TenCapBac
        FROM CapBac
        WHERE DiemYeuCau <= @tongDiem
        ORDER BY DiemYeuCau DESC
      `);

    const maCapBacNguoiDung =
      capBacTongRes.recordset.length > 0
        ? capBacTongRes.recordset[0].MaCapBac
        : 1;

    const tenCapBacNguoiDung =
      capBacTongRes.recordset.length > 0
        ? capBacTongRes.recordset[0].TenCapBac
        : 'Hạng đồng';

    await new sql.Request(transaction)
      .input('maNguoiDung', sql.Int, maNguoiDung)
      .input('tongDiem', sql.Int, diemCapBacMoi)
      .input('maCapBac', sql.Int, maCapBacNguoiDung)
      .query(`
        UPDATE NguoiDung
        SET
          DiemSo = @tongDiem,
          MaCapBac = @maCapBac
        WHERE MaNguoiDung = @maNguoiDung
      `);

    await transaction.commit();

    console.log('✅ Đã cập nhật SQL:', {
      maNguoiDung,
      maChuDe,
      biXuThua,
      soCauDung: dungHopLe,
      soCauSai: saiHopLe,
      soCauChuaLam: chuaLamHopLe,
      diemChuDeCu,
      diemChuDeThayDoi,
      diemChuDeMoi,
      maCapBacChuDe,
      diemCapBacCu,
      diemCapBacThayDoi,
      diemCapBacMoi,
      maCapBacNguoiDung,
    });

    return {
      maBaiLam,
      biXuThua,
      soCauChuaLam: chuaLamHopLe,
      diemChuDeCu,
      diemChuDeThayDoi,
      diemChuDeMoi,
      maCapBacChuDe,
      tenCapBacChuDe,
      diemCapBacCu,
      diemCapBacThayDoi,
      diemCapBacMoi,
      maCapBacNguoiDung,
      tenCapBacNguoiDung,
      soCauDung: dungHopLe,
      soCauSai: saiHopLe,
    };
  } catch (error) {
    if (daBatDauTransaction) {
      await transaction.rollback();
    }

    throw error;
  }
}

async function layChiTietXemLai(maBaiLam) {
  const pool = await connectDB();

  const baiLamRes = await pool
    .request()
    .input('maBaiLam', sql.Int, maBaiLam)
    .query(`
      SELECT
        bl.MaBaiLam,
        bl.MaNguoiDung,
        bl.MaChuDe,
        cd.TenChuDe,
        bl.SoCauDung,
        bl.SoCauSai,
        bl.TongDiem,
        DATEDIFF(
          SECOND,
          bl.ThoiGianBatDau,
          bl.ThoiGianKetThuc
        ) AS ThoiGianLamGiay
      FROM BaiLam bl
      INNER JOIN ChuDe cd
        ON bl.MaChuDe = cd.MaChuDe
      WHERE bl.MaBaiLam = @maBaiLam
    `);

  if (baiLamRes.recordset.length === 0) {
    return null;
  }

  let chiTietRes = await pool
    .request()
    .input('maBaiLam', sql.Int, maBaiLam)
    .query(`
      SELECT
        ct.ThuTuCau,
        ch.MaCauHoi,
        ch.MaChuDe,
        cd.TenChuDe,
        ch.NoiDungCauHoi,
        ls.MaDapAnDaChon,
        ISNULL(ls.TrangThaiDungSai, 0) AS TrangThaiDungSai,
        da.MaDapAn,
        da.NoiDungDapAn,
        da.LaDapAnDung
      FROM ChiTietLamBai ct
      INNER JOIN CauHoi ch
        ON ct.MaCauHoi = ch.MaCauHoi
      INNER JOIN ChuDe cd
        ON ch.MaChuDe = cd.MaChuDe
      LEFT JOIN LichSuTraLoi ls
        ON ls.MaBaiLam = ct.MaBaiLam
        AND ls.MaCauHoi = ct.MaCauHoi
      INNER JOIN DapAn da
        ON da.MaCauHoi = ch.MaCauHoi
      WHERE ct.MaBaiLam = @maBaiLam
      ORDER BY ct.ThuTuCau ASC, da.MaDapAn ASC
    `);

  // Nếu chưa có ChiTietLamBai thì lấy dữ liệu từ LichSuTraLoi.
  if (chiTietRes.recordset.length === 0) {
    chiTietRes = await pool
      .request()
      .input('maBaiLam', sql.Int, maBaiLam)
      .query(`
        SELECT
          DENSE_RANK() OVER (
            ORDER BY ls.MaLichSu ASC
          ) AS ThuTuCau,
          ch.MaCauHoi,
          ch.MaChuDe,
          cd.TenChuDe,
          ch.NoiDungCauHoi,
          ls.MaDapAnDaChon,
          ls.TrangThaiDungSai,
          da.MaDapAn,
          da.NoiDungDapAn,
          da.LaDapAnDung
        FROM LichSuTraLoi ls
        INNER JOIN CauHoi ch
          ON ls.MaCauHoi = ch.MaCauHoi
        INNER JOIN ChuDe cd
          ON ch.MaChuDe = cd.MaChuDe
        INNER JOIN DapAn da
          ON da.MaCauHoi = ch.MaCauHoi
        WHERE ls.MaBaiLam = @maBaiLam
        ORDER BY ls.MaLichSu ASC, da.MaDapAn ASC
      `);
  }

  return {
    baiLam: baiLamRes.recordset[0],
    rows: chiTietRes.recordset,
  };
}

// Lưu ghi chú bài làm
async function luuGhiChu({ maBaiLam, maNguoiDung, noiDungGhiChu }) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('maBaiLam', sql.Int, maBaiLam)
    .input('maNguoiDung', sql.Int, maNguoiDung)
    .input('noiDungGhiChu', sql.NVarChar(sql.MAX), noiDungGhiChu)
    .query(`
            INSERT INTO dbo.GhiChuBaiLam (
                MaBaiLam,
                MaNguoiDung,
                NoiDungGhiChu
            )
            OUTPUT INSERTED.MaGhiChu
            SELECT
                @maBaiLam,
                @maNguoiDung,
                @noiDungGhiChu
            WHERE EXISTS (
                SELECT 1
                FROM dbo.BaiLam
                WHERE MaBaiLam = @maBaiLam
                  AND MaNguoiDung = @maNguoiDung
            );
        `);

  if (result.recordset.length === 0) {
    throw new Error('Bài làm không tồn tại hoặc không thuộc người dùng này.');
  }

  return result.recordset[0].MaGhiChu;
}

// Lấy ghi chú theo mã bài làm
async function layGhiChu(maBaiLam) {
  const pool = await connectDB();

  const result = await pool.request()
    .input('maBaiLam', sql.Int, maBaiLam)
    .query(`
      SELECT TOP 1
        MaGhiChu,
        MaBaiLam,
        NoiDungGhiChu,
        ThoiGianTao
      FROM dbo.GhiChuBaiLam
      WHERE MaBaiLam = @maBaiLam
      ORDER BY ThoiGianTao DESC
    `);

  return result.recordset.length > 0
    ? result.recordset[0]
    : null;
}

module.exports = {
  capNhatDiemChuDe,
  layChiTietXemLai,
  luuGhiChu,
  layGhiChu,
};