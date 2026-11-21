const express = require('express');
const cors = require('cors');
const nguoiDungRoutes = require('./routes/nguoiDungRoutes');
const authRoutes = require('./routes/authRoutes');

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/api/nguoi-dung', nguoiDungRoutes);

// Route đăng nhập
app.use('/api/auth', authRoutes);

// Kiểm tra API
app.get('/', (req, res) => {
    res.json({
        message: 'UngDungDoVui API đang hoạt động!'
    });
});

module.exports = app;