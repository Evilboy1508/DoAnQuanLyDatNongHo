const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  user: process.env.DB_USER || 'postgres',
  host: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'doan',
  password: process.env.DB_PASSWORD || '150808',
  port: process.env.DB_PORT || 5432,
});

module.exports = pool;

const express = require('express');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

// Import route
const userRoutes = require('./routes/userRoutes');
const landRoutes = require('./routes/landRoutes');

// Use route
app.use('/users', userRoutes);
app.use('/land-requests', landRoutes);

// Middleware xử lý lỗi nếu có
const { errorHandler } = require('./middlewares/errorMiddleware');
app.use(errorHandler);

// Start server
const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
  console.log(`✅ Server is running at http://localhost:${PORT}`);
});