
require('dotenv').config();

const sql = require('mssql/msnodesqlv8');

const config = {
    driver: 'msnodesqlv8',

    connectionString:
        `Driver={ODBC Driver 18 for SQL Server};` +
        `Server=${process.env.DB_SERVER}\\${process.env.DB_INSTANCE};` +
        `Database=${process.env.DB_NAME};` +
        `Trusted_Connection=Yes;` +
        `Encrypt=Yes;` +
        `TrustServerCertificate=Yes;`,

    pool: {
        max: 10,
        min: 0,
        idleTimeoutMillis: 30000
    }
};

const poolPromise = new sql.ConnectionPool(config)
    .connect()
    .then(pool => {
        console.log('Kết nối SQL Server thành công!');
        return pool;
    })
    .catch(error => {
        console.error('Lỗi kết nối SQL Server:', error);
        throw error;
    });

module.exports = {
    sql,
    poolPromise
};
