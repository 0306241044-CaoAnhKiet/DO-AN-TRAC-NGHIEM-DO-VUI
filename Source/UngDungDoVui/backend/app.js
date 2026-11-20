const express = require('express');
const cors = require('cors');
const chuDeRoutes = require('./routes/chuDeRoutes');
const cauHoiRoutes = require('./routes/cauHoiRoutes');

const app = express();

app.use(cors({ origin: '*' }));
app.use(express.json());

app.use('/api/chu-de', chuDeRoutes);
app.use('/api/cau-hoi', cauHoiRoutes);

module.exports = app;