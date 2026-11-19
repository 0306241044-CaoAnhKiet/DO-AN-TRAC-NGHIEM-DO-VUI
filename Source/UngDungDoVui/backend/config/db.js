const sql = require('mssql/msnodesqlv8');

const dbConfig = {
  connectionString:
    'Driver={SQL Server};Server=localhost;Database=DoVuiDB;Trusted_Connection=yes;',
};

const poolPromise = new sql.ConnectionPool(dbConfig)
  .connect()
  .then((pool) => {
    console.log('Đã kết nối SQL Server thành công (Windows Authentication)!');
    return pool;
  })
  .catch((err) => {
    console.error('Lỗi kết nối SQL Server:', err);
    throw err;
  });

module.exports = {
  sql,
  poolPromise,
};