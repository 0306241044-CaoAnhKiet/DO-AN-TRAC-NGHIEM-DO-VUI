const express = require('express');
const cors = require('cors');
const xepHangRoutes = require('./routes/xepHangRoutes');

const app = express();

app.use(cors({ origin: '*' }));
app.use(express.json());

app.use('/api/xep-hang', xepHangRoutes);

module.exports = app;