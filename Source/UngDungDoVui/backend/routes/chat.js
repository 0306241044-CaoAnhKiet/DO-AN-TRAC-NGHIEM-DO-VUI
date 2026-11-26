
const express = require('express');
const router = express.Router();
const { sql, connectDB } = require('../config/database');

// Lấy hoặc tạo cuộc trò chuyện của User với Admin
async function layCuocTroChuyen(maNguoiDung) {
    const pool = await connectDB();

    // Tìm Admin
    const admin = await pool.request().query(`
    SELECT TOP 1 MaNguoiDung
    FROM NguoiDung
    WHERE QuyenTruyCap = N'Admin'
    ORDER BY MaNguoiDung
  `);

    if (admin.recordset.length === 0) {
        throw new Error('Không tìm thấy Admin');
    }

    const maAdmin = admin.recordset[0].MaNguoiDung;

    // Kiểm tra cuộc trò chuyện đã tồn tại chưa
    let result = await pool.request()
        .input('MaAdmin', sql.Int, maAdmin)
        .input('MaNguoiDung', sql.Int, maNguoiDung)
        .query(`
      SELECT MaCuocTroChuyen
      FROM CuocTroChuyen
      WHERE MaAdmin = @MaAdmin
        AND MaNguoiDung = @MaNguoiDung
    `);

    // Nếu chưa có thì tạo mới
    if (result.recordset.length === 0) {
        result = await pool.request()
            .input('MaAdmin', sql.Int, maAdmin)
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .query(`
        INSERT INTO CuocTroChuyen
          (MaAdmin, MaNguoiDung, ThoiGianTao, TrangThai)
        OUTPUT INSERTED.MaCuocTroChuyen
        VALUES
          (@MaAdmin, @MaNguoiDung, GETDATE(), 1)
      `);
    }

    return result.recordset[0].MaCuocTroChuyen;
}

// GET: Lấy toàn bộ tin nhắn của User
router.get('/nguoi-dung/:maNguoiDung', async (req, res) => {
    try {
        const maNguoiDung = parseInt(req.params.maNguoiDung);

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ'
            });
        }

        const pool = await connectDB();
        const maCuocTroChuyen = await layCuocTroChuyen(maNguoiDung);

        const result = await pool.request()
            .input('MaCuocTroChuyen', sql.Int, maCuocTroChuyen)
            .query(`
        SELECT
          MaTinNhan,
          MaCuocTroChuyen,
          MaNguoiGui,
          NoiDung,
          ThoiGianGui,
          DaDoc
        FROM TinNhan
        WHERE MaCuocTroChuyen = @MaCuocTroChuyen
        ORDER BY ThoiGianGui ASC, MaTinNhan ASC
      `);

        // Đánh dấu tin nhắn Admin đã được User đọc
        await pool.request()
            .input('MaCuocTroChuyen', sql.Int, maCuocTroChuyen)
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .query(`
        UPDATE TinNhan
        SET DaDoc = 1
        WHERE MaCuocTroChuyen = @MaCuocTroChuyen
          AND MaNguoiGui <> @MaNguoiDung
          AND DaDoc = 0
      `);

        res.json({
            success: true,
            maCuocTroChuyen,
            data: result.recordset
        });

    } catch (error) {
        console.error('Lỗi lấy tin nhắn:', error);

        res.status(500).json({
            success: false,
            message: 'Không thể lấy tin nhắn'
        });
    }
});

// POST: User gửi tin nhắn
router.post('/nguoi-dung/:maNguoiDung', async (req, res) => {
    try {
        const maNguoiDung = parseInt(req.params.maNguoiDung);
        const noiDung = req.body.noiDung?.trim();

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ'
            });
        }

        if (!noiDung) {
            return res.status(400).json({
                success: false,
                message: 'Nội dung không được để trống'
            });
        }

        const pool = await connectDB();
        const maCuocTroChuyen = await layCuocTroChuyen(maNguoiDung);

        const result = await pool.request()
            .input('MaCuocTroChuyen', sql.Int, maCuocTroChuyen)
            .input('MaNguoiGui', sql.Int, maNguoiDung)
            .input('NoiDung', sql.NVarChar(sql.MAX), noiDung)
            .query(`
        INSERT INTO TinNhan
          (MaCuocTroChuyen, MaNguoiGui, NoiDung, ThoiGianGui, DaDoc)
        OUTPUT INSERTED.*
        VALUES
          (@MaCuocTroChuyen, @MaNguoiGui, @NoiDung, GETDATE(), 0)
      `);

        const tinNhan = result.recordset[0];

        const io = req.app.get('io');
        io.to('admins').emit('tin_nhan_moi', tinNhan);

        res.json({
            success: true,
            message: 'Gửi tin nhắn thành công',
            data: tinNhan
        });

    } catch (error) {
        console.error('Lỗi gửi tin nhắn:', error);

        res.status(500).json({
            success: false,
            message: 'Không thể gửi tin nhắn'
        });
    }
});

// ADMIN: Lấy danh sách các cuộc trò chuyện
router.get('/admin', async (req, res) => {
    try {
        const pool = await connectDB();

        const result = await pool.request().query(`
            SELECT
                CT.MaCuocTroChuyen,
                ND.MaNguoiDung,
                ND.TenHienThi,
                ND.AnhDaiDien,
                TN.NoiDung AS TinNhanCuoi,
                TN.ThoiGianGui,
                TN.MaNguoiGui,
                (
                    SELECT COUNT(*)
                    FROM TinNhan T
                    WHERE T.MaCuocTroChuyen = CT.MaCuocTroChuyen
                      AND T.MaNguoiGui = ND.MaNguoiDung
                      AND T.DaDoc = 0
                ) AS SoTinChuaDoc
            FROM CuocTroChuyen CT
            INNER JOIN NguoiDung ND
                ON ND.MaNguoiDung = CT.MaNguoiDung
            OUTER APPLY (
                SELECT TOP 1
                    NoiDung,
                    ThoiGianGui,
                    MaNguoiGui
                FROM TinNhan
                WHERE MaCuocTroChuyen = CT.MaCuocTroChuyen
                ORDER BY ThoiGianGui DESC, MaTinNhan DESC
            ) TN
            WHERE ND.QuyenTruyCap = N'User'
            ORDER BY TN.ThoiGianGui DESC
        `);

        res.json({
            success: true,
            data: result.recordset
        });

    } catch (error) {
        console.error('Lỗi lấy danh sách chat Admin:', error);
        res.status(500).json({
            success: false,
            message: 'Không thể lấy danh sách chat'
        });
    }
});

// ADMIN: Lấy tin nhắn với một User
router.get('/admin/nguoi-dung/:maNguoiDung', async (req, res) => {
    try {
        const maNguoiDung = parseInt(req.params.maNguoiDung);
        const maAdmin = parseInt(req.query.maAdmin);

        const pool = await connectDB();

        const kiemTraAdmin = await pool.request()
            .input('MaAdmin', sql.Int, maAdmin)
            .query(`
                SELECT MaNguoiDung
                FROM NguoiDung
                WHERE MaNguoiDung = @MaAdmin
                  AND QuyenTruyCap = N'Admin'
            `);

        if (kiemTraAdmin.recordset.length === 0) {
            return res.status(403).json({
                success: false,
                message: 'Tài khoản không có quyền Admin'
            });
        }

        const cuocTroChuyen = await pool.request()
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .query(`
                SELECT TOP 1 MaCuocTroChuyen
                FROM CuocTroChuyen
                WHERE MaNguoiDung = @MaNguoiDung
            `);

        if (cuocTroChuyen.recordset.length === 0) {
            return res.json({
                success: true,
                data: []
            });
        }

        const maCuocTroChuyen =
            cuocTroChuyen.recordset[0].MaCuocTroChuyen;

        const result = await pool.request()
            .input('MaCuocTroChuyen', sql.Int, maCuocTroChuyen)
            .query(`
                SELECT *
                FROM TinNhan
                WHERE MaCuocTroChuyen = @MaCuocTroChuyen
                ORDER BY ThoiGianGui ASC, MaTinNhan ASC
            `);

        // Đánh dấu tin nhắn User đã được Admin đọc
        await pool.request()
            .input('MaCuocTroChuyen', sql.Int, maCuocTroChuyen)
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .query(`
                UPDATE TinNhan
                SET DaDoc = 1
                WHERE MaCuocTroChuyen = @MaCuocTroChuyen
                  AND MaNguoiGui = @MaNguoiDung
                  AND DaDoc = 0
            `);

        res.json({
            success: true,
            data: result.recordset
        });

    } catch (error) {
        console.error('Lỗi Admin lấy tin nhắn:', error);
        res.status(500).json({
            success: false,
            message: 'Không thể lấy tin nhắn'
        });
    }
});


// ADMIN: Gửi tin nhắn cho User
router.post('/admin/nguoi-dung/:maNguoiDung', async (req, res) => {
    try {
        const maNguoiDung = parseInt(req.params.maNguoiDung);
        const maAdmin = parseInt(req.body.maAdmin);
        const noiDung = req.body.noiDung?.trim();

        if (!noiDung) {
            return res.status(400).json({
                success: false,
                message: 'Nội dung không được để trống'
            });
        }

        const pool = await connectDB();

        const kiemTraAdmin = await pool.request()
            .input('MaAdmin', sql.Int, maAdmin)
            .query(`
                SELECT MaNguoiDung
                FROM NguoiDung
                WHERE MaNguoiDung = @MaAdmin
                  AND QuyenTruyCap = N'Admin'
            `);

        if (kiemTraAdmin.recordset.length === 0) {
            return res.status(403).json({
                success: false,
                message: 'Tài khoản không có quyền Admin'
            });
        }

        const cuocTroChuyen = await pool.request()
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .query(`
                SELECT TOP 1 MaCuocTroChuyen
                FROM CuocTroChuyen
                WHERE MaNguoiDung = @MaNguoiDung
            `);

        if (cuocTroChuyen.recordset.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy cuộc trò chuyện'
            });
        }

        const maCuocTroChuyen =
            cuocTroChuyen.recordset[0].MaCuocTroChuyen;

        const result = await pool.request()
            .input('MaCuocTroChuyen', sql.Int, maCuocTroChuyen)
            .input('MaNguoiGui', sql.Int, maAdmin)
            .input('NoiDung', sql.NVarChar(sql.MAX), noiDung)
            .query(`
                INSERT INTO TinNhan
                    (MaCuocTroChuyen, MaNguoiGui, NoiDung, ThoiGianGui, DaDoc)
                OUTPUT INSERTED.*
                VALUES
                    (@MaCuocTroChuyen, @MaNguoiGui, @NoiDung, GETDATE(), 0)
            `);

        const tinNhan = result.recordset[0];

        const io = req.app.get('io');

        // Gửi thông báo đến User đang mở chat
        io.to(`user_${maNguoiDung}`).emit('tin_nhan_moi', tinNhan);

        // Cập nhật các màn hình Admin
        io.to('admins').emit('tin_nhan_moi', tinNhan);

        res.json({
            success: true,
            message: 'Gửi tin nhắn thành công',
            data: tinNhan
        });

    } catch (error) {
        console.error('Lỗi Admin gửi tin nhắn:', error);
        res.status(500).json({
            success: false,
            message: 'Không thể gửi tin nhắn'
        });
    }
});

module.exports = router;
