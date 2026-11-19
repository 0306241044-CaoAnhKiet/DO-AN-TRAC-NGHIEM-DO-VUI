require('dotenv').config();
const sql = require('mssql/msnodesqlv8');

const server = process.env.DB_SERVER || 'localhost';
const database = process.env.DB_NAME || 'DoVuiDB';

const dbConfig = {
  connectionString: `Driver={SQL Server};Server=${server};Database=${database};Trusted_Connection=yes;`,
};

const poolPromise = new sql.ConnectionPool(dbConfig)
  .connect()
  .then((pool) => {
    console.log(`Đã kết nối SQL Server thành công (${server} - Windows Auth)!`);
    return pool;
  })
  .catch((err) => {
    console.error('Lỗi kết nối SQL Server:', err);
    throw err;
  });

module.exports = { sql, poolPromise };