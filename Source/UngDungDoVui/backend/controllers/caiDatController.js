const { sql, connectDB } = require('../config/database');

// GET: Lấy toàn bộ cài đặt
async function getCaiDat(req, res) {
    try {
        const maNguoiDung = parseInt(req.params.maNguoiDung, 10);

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ!',
            });
        }

        const pool = await connectDB();

        const result = await pool.request()
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .query(`
                IF NOT EXISTS (SELECT 1 FROM CaiDat WHERE MaNguoiDung = @MaNguoiDung)
                   AND EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
                BEGIN
                    INSERT INTO CaiDat (MaNguoiDung, GiaoDien)
                    VALUES (@MaNguoiDung, N'Sáng');
                END;

                SELECT TOP 1 *
                FROM CaiDat
                WHERE MaNguoiDung = @MaNguoiDung;
            `);

        if (result.recordset.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy cài đặt của người dùng!',
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Lấy cài đặt thành công.',
            data: result.recordset[0],
        });

    } catch (error) {
        console.error('Lỗi lấy cài đặt:', error);

        return res.status(500).json({
            success: false,
            message: error.message,
        });
    }
}

// PUT: Cập nhật giao diện theo mã người dùng
async function updateGiaoDien(req, res) {
    try {
        const maNguoiDung = parseInt(req.params.maNguoiDung, 10);
        const GiaoDien = String(req.body.GiaoDien || req.body.giaoDien || '').trim();

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ!',
            });
        }

        if (!['Sáng', 'Tối'].includes(GiaoDien)) {
            return res.status(400).json({
                success: false,
                message: 'Giao diện chỉ được phép là Sáng hoặc Tối.',
            });
        }

        const pool = await connectDB();

        const result = await pool.request()
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .input('GiaoDien', sql.NVarChar(10), GiaoDien)
            .query(`
                IF EXISTS (SELECT 1 FROM CaiDat WHERE MaNguoiDung = @MaNguoiDung)
                BEGIN
                    UPDATE CaiDat
                    SET GiaoDien = @GiaoDien
                    WHERE MaNguoiDung = @MaNguoiDung;
                END
                ELSE IF EXISTS (SELECT 1 FROM NguoiDung WHERE MaNguoiDung = @MaNguoiDung)
                BEGIN
                    INSERT INTO CaiDat (MaNguoiDung, GiaoDien)
                    VALUES (@MaNguoiDung, @GiaoDien);
                END;
            `);

        if (result.rowsAffected[0] === 0) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy cài đặt của người dùng!',
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Cập nhật giao diện thành công.',
            data: {
                giaoDien: GiaoDien,
            },
        });

    } catch (error) {
        console.error('Lỗi cập nhật giao diện:', error);

        return res.status(500).json({
            success: false,
            message: error.message,
        });
    }
}

module.exports = {
    getCaiDat,
    updateGiaoDien,
};