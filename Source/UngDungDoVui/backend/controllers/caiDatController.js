const { sql, connectDB } = require('../config/database');

// Lấy giao diện theo mã người dùng
async function layGiaoDien(req, res) {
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
        SELECT TOP 1 GiaoDien
        FROM CaiDat
        WHERE MaNguoiDung = @MaNguoiDung
      `);

        if (result.recordset.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy cài đặt của người dùng!',
            });
        }

        return res.status(200).json({
            success: true,
            data: {
                giaoDien: result.recordset[0].GiaoDien,
            },
        });
    } catch (error) {
        console.error('Lỗi lấy giao diện:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể lấy giao diện!',
        });
    }
}

// Cập nhật giao diện theo mã người dùng
async function capNhatGiaoDien(req, res) {
    try {
        const maNguoiDung = parseInt(req.params.maNguoiDung, 10);
        const giaoDien = String(req.body.giaoDien || '').trim();

        if (!Number.isInteger(maNguoiDung) || maNguoiDung <= 0) {
            return res.status(400).json({
                success: false,
                message: 'Mã người dùng không hợp lệ!',
            });
        }

        if (!['Sáng', 'Tối'].includes(giaoDien)) {
            return res.status(400).json({
                success: false,
                message: 'Giao diện chỉ được là Sáng hoặc Tối!',
            });
        }

        const pool = await connectDB();

        const result = await pool.request()
            .input('MaNguoiDung', sql.Int, maNguoiDung)
            .input('GiaoDien', sql.NVarChar(10), giaoDien)
            .query(`
        UPDATE CaiDat
        SET GiaoDien = @GiaoDien
        WHERE MaNguoiDung = @MaNguoiDung
      `);

        if (result.rowsAffected[0] === 0) {
            return res.status(404).json({
                success: false,
                message: 'Không tìm thấy cài đặt của người dùng!',
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Cập nhật giao diện thành công!',
            data: {
                giaoDien,
            },
        });
    } catch (error) {
        console.error('Lỗi cập nhật giao diện:', error);

        return res.status(500).json({
            success: false,
            message: 'Không thể cập nhật giao diện!',
        });
    }
}

module.exports = {
    layGiaoDien,
    capNhatGiaoDien,
};