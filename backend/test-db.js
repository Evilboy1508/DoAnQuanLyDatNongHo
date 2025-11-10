const pool = require('./db');

pool.query('SELECT NOW()', (err, res) => {
  if (err) {
    console.error('❌ Lỗi kết nối DB:', err.message);
  } else {
    console.log('✅ Kết nối thành công:', res.rows);
  }
  pool.end();
});
