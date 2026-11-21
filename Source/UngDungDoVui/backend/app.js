
const express = require('express');
const cors = require('cors');

const authRoutes = require('./routes/authRoutes');
const nguoiDungRoutes = require('./routes/nguoiDungRoutes');
const diemDanhRoutes = require('./routes/diemDanhRoutes');
const chuDeRoutes = require('./routes/chuDeRoutes');

const xepHangRoutes = require('./routes/xepHangRoutes');

const express = require('express');
const cors = require('cors');

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/api/chu-de', chuDeRoutes);

// Route xác thực
app.use('/api/auth', authRoutes);

// Route người dùng
app.use('/api/nguoi-dung', nguoiDungRoutes);

// Route điểm danh
app.use('/api/diem-danh', diemDanhRoutes);

// Route bảng xếp hạng
app.use('/api/xep-hang', xepHangRoutes);

// Kiểm tra API
app.get('/', (req, res) => {
    res.json({
        message: 'UngDungDoVui API đang hoạt động!'
    });
});

module.exports = app;
// API kiểm tra Backend
app.get('/', (req, res) => {
    res.json({
        success: true,
        message: 'Backend Đố Vui đang hoạt động!'
    });
});

// API kiểm tra SQL Server
app.get('/api/test-database', async (req, res) => {
    try {
        const { poolPromise } = require('./config/database');

        const pool = await poolPromise;

        const result = await pool.request().query(`
            SELECT DB_NAME() AS TenDatabase
        `);

        res.json({
            success: true,
            message: 'Kết nối SQL Server thành công!',
            database: result.recordset[0].TenDatabase
        });

    } catch (error) {
        console.error(error);

        res.status(500).json({
            success: false,
            message: 'Không thể kết nối SQL Server'
        });
    }
});
const chuDeRoutes = require('./routes/chuDeRoutes');

// Các API
app.use('/api/chu-de', chuDeRoutes);
const cauHoiRoutes = require('./routes/cauHoiRoutes');

app.use('/api/cau-hoi', cauHoiRoutes);
const nguoiDungRoutes = require('./routes/nguoiDungRoutes');

app.use('/api/nguoi-dung', nguoiDungRoutes);
const capBacRoutes = require('./routes/capBacRoutes');
app.use('/api/cap-bac', capBacRoutes);
const caiDatRoutes = require('./routes/caiDatRoutes');
app.use('/api/cai-dat', caiDatRoutes);
const tongQuanRoutes = require('./routes/tongQuanRoutes');
app.use('/api/tong-quan', tongQuanRoutes);
module.exports = app;
