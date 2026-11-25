
const sql = require('mssql');
require('dotenv').config();

const config = {
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    server: process.env.DB_SERVER || 'localhost',
    port: Number(process.env.DB_PORT) || 1433,
    database: process.env.DB_DATABASE || 'DoVuiDB',

    options: {
        encrypt: false,
        trustServerCertificate: true,
        useUTC: false

    },

    pool: {
        max: 10,
        min: 0,
        idleTimeoutMillis: 30000
    }
};

let pool;

const connectDB = async () => {
    try {
        if (pool) return pool;

        pool = await new sql.ConnectionPool(config).connect();

        console.log('Kết nối SQL Server thành công!');

        return pool;
    } catch (error) {
        pool = null;
        console.error('Lỗi kết nối SQL Server:', error.message);
        throw error;
    }
};

module.exports = { sql, connectDB };

//Khởi chạy node js kết nối SQL
//$env:Path += ";C:\Program Files\nodejs"
//cd "D:\DO-AN-TRAC-NGHIEM-DO-VUI\Source\UngDungDoVui\backend"
//npm run dev
// cài lại thư viện khi gặp lỗi : npm install
