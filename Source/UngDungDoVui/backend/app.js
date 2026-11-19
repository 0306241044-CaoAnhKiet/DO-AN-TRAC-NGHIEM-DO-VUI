const express = require('express');
const cors = require('cors');
const chuDeRoutes = require('./routes/chuDeRoutes');

const app = express();
app.use(cors());
app.use(express.json());

app.use('/api/chu-de', chuDeRoutes);

module.exports = app;