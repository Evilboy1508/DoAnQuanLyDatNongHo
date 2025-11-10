const express = require('express');
const router = express.Router();
const pool = require('../pool');

// Lấy tất cả vùng đất
router.get('/', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM land_requests');
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Lấy chi tiết vùng đất theo id
router.get('/:id', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM land_requests WHERE id = $1', [req.params.id]);
    if (result.rows.length === 0) return res.status(404).json({ error: 'Land request not found' });
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Cập nhật trạng thái vùng đất theo id (PATCH)
router.patch('/:id', async (req, res) => {
  try {
    const { status } = req.body;
    const validStatuses = ['approved', 'rejected', 'pending'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: 'Trạng thái không hợp lệ' });
    }

    const result = await pool.query(
      'UPDATE land_requests SET status = $1 WHERE id = $2 RETURNING *',
      [status, req.params.id]
    );

    if (result.rowCount === 0) {
      return res.status(404).json({ error: 'Không tìm thấy vùng đất' });
    }

    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Thêm endpoint POST để tạo vùng đất mới
router.post('/', async (req, res) => {
  try {
    const { user_id, user_email, region_name, location, area, polygon_points, status } = req.body;
    if (!user_id || !user_email || !region_name || !location || !area || !polygon_points || !status) {
      return res.status(400).json({ message: 'Thiếu thông tin bắt buộc' });
    }

    const result = await pool.query(
      'INSERT INTO land_requests (user_id, user_email, region_name, location, area, polygon_points, status) VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING *',
      [user_id, user_email, region_name, location, area, polygon_points, status]
    );

    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;