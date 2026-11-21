
const express = require('express');
const cors = require('cors');
const nguoiDungRoutes = require('./routes/nguoiDungRoutes');
const authRoutes = require('./routes/authRoutes');
const nguoiDungRoutes = require('./routes/nguoiDungRoutes');
const diemDanhRoutes = require('./routes/diemDanhRoutes');
const chuDeRoutes = require('./routes/chuDeRoutes');

const xepHangRoutes = require('./routes/xepHangRoutes');

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.use('/api/chu-de', chuDeRoutes);
app.use('/api/nguoi-dung', nguoiDungRoutes);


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
