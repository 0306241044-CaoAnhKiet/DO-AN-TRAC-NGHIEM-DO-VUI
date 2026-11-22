const express = require('express');
const cors = require('cors');

const chuDeRoutes = require('./routes/chuDeRoutes');
const cauHoiRoutes = require('./routes/cauHoiRoutes');

const app = express();

app.use(cors({ origin: '*' }));
app.use(express.json());

app.use('/api/chu-de', chuDeRoutes);
app.use('/api/cau-hoi', cauHoiRoutes);


const authRoutes = require('./routes/authRoutes');

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Route đăng nhập
app.use('/api/auth', authRoutes);

// Kiểm tra API
app.get('/', (req, res) => {
    res.json({
        message: 'UngDungDoVui API đang hoạt động!'
    });
});


module.exports = app;