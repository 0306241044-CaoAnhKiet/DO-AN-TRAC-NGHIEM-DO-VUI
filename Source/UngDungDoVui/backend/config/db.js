const sql = require('mssql');
require('dotenv').config();

const config = {
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  server: process.env.DB_SERVER || 'localhost',
  port: Number(process.env.DB_PORT) || 1434,
  database: process.env.DB_DATABASE || 'DoVuiDB',
  options: {
    encrypt: false,
    trustServerCertificate: true,
  },
};

const poolPromise = new sql.ConnectionPool(config)
  .connect()
  .then((pool) => {
    console.log('Kết nối SQL Server thành công (Bảng xếp hạng)!');
    return pool;
  })
  .catch((err) => {
    console.error('Lỗi kết nối SQL Server (db.js):', err);
    throw err;
  });

module.exports = { sql, poolPromise };