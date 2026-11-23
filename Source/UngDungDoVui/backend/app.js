
const express = require('express');
const cors = require('cors');

const app = express();

// ==================== MIDDLEWARE ====================

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ==================== IMPORT ROUTES ====================

const authRoutes = require('./routes/authRoutes');
const nguoiDungRoutes = require('./routes/nguoiDungRoutes');
const chuDeRoutes = require('./routes/chuDeRoutes');
const cauHoiRoutes = require('./routes/cauHoiRoutes');
const capBacRoutes = require('./routes/capBacRoutes');
const caiDatRoutes = require('./routes/caiDatRoutes');
const tongQuanRoutes = require('./routes/tongQuanRoutes');

const diemDanhRoutes = require('./routes/diemDanhRoutes');
const xepHangRoutes = require('./routes/xepHangRoutes');
const lichSuTraLoiRoutes = require('./routes/lichSuTraLoiRoutes');
const baiLamRoutes = require('./routes/baiLamRoutes');

// ==================== API KIỂM TRA BACKEND ====================

app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'Backend Đố Vui đang hoạt động!'
  });
});

// ==================== API KIỂM TRA SQL SERVER ====================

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

// ==================== ĐĂNG NHẬP, ĐĂNG KÝ ====================

app.use('/api/auth', authRoutes);

// ==================== NGƯỜI DÙNG ====================

app.use('/api/nguoi-dung', nguoiDungRoutes);

// ==================== CHỦ ĐỀ ====================

app.use('/api/chu-de', chuDeRoutes);

// ==================== CÂU HỎI ====================

app.use('/api/cau-hoi', cauHoiRoutes);

// ==================== BÀI LÀM ====================

app.use('/api/bai-lam', baiLamRoutes);

// ==================== ĐIỂM DANH ====================

app.use('/api/diem-danh', diemDanhRoutes);

// ==================== LỊCH SỬ TRẢ LỜI ====================

app.use('/api/lich-su', lichSuTraLoiRoutes);

// ==================== XẾP HẠNG ====================

app.use('/api/xep-hang', xepHangRoutes);

// ==================== CẤP BẬC ====================

app.use('/api/cap-bac', capBacRoutes);

// ==================== CÀI ĐẶT SÁNG TỐI ====================

app.use('/api/cai-dat', caiDatRoutes);

// ==================== TỔNG QUAN ====================

app.use('/api/tong-quan', tongQuanRoutes);

module.exports = app;
