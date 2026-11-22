
const express = require('express');
const cors = require('cors');

const authRoutes = require('./routes/authRoutes');
const nguoiDungRoutes = require('./routes/nguoiDungRoutes');
const chuDeRoutes = require('./routes/chuDeRoutes');
const diemDanhRoutes = require('./routes/diemDanhRoutes');
const xepHangRoutes = require('./routes/xepHangRoutes');
const lichSuTraLoiRoutes = require('./routes/lichSuTraLoiRoutes');




const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Route lịch sử trả lời
app.use('/api/lich-su', lichSuTraLoiRoutes);

// Route đăng nhập, đăng ký, đổi mật khẩu
app.use('/api/auth', authRoutes);

// Route thông tin người dùng, hồ sơ cá nhân
app.use('/api/nguoi-dung', nguoiDungRoutes);

// Route chủ đề
app.use('/api/chu-de', chuDeRoutes);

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
