const express = require('express');
const cors = require('cors');

const authRoutes = require('./routes/authRoutes');
const chuDeRoutes = require('./routes/chuDeRoutes');
const cauHoiRoutes = require('./routes/cauHoiRoutes');
const baiLamRoutes = require('./routes/baiLamRoutes');

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Tự động ghi nhớ MaNguoiDung vừa đăng nhập thành công (không sửa code đăng nhập)
app.use('/api/auth/dang-nhap', (req, res, next) => {
  const originalJson = res.json.bind(res);
  res.json = (body) => {
    try {
      const nd = body?.data?.nguoiDung;
      const maND = parseInt(
        nd?.maNguoiDung ?? nd?.MaNguoiDung ?? nd?.id ?? nd?.userId,
        10
      );
      if (body?.success === true && !Number.isNaN(maND) && maND > 0) {
        app.locals.currentMaNguoiDung = maND;
        console.log('👤 Đang dùng tài khoản:', {
          maNguoiDung: maND,
          tenTaiKhoan: nd?.tenTaiKhoan ?? nd?.TenTaiKhoan,
        });
      }
    } catch (_) {}
    return originalJson(body);
  };
  next();
});

// Route đăng nhập
app.use('/api/auth', authRoutes);

// Route chủ đề, câu hỏi và nộp bài
app.use('/api/chu-de', chuDeRoutes);
app.use('/api/cau-hoi', cauHoiRoutes);
app.use('/api/bai-lam', baiLamRoutes);

// Kiểm tra API
app.get('/', (req, res) => {
  res.json({
    message: 'UngDungDoVui API đang hoạt động!',
  });
});

module.exports = app;