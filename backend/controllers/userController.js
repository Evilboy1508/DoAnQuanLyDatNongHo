const pool = require("../db");

// 📌 Lấy tất cả users
const getUsers = async (req, res) => {
  try {
    const result = await pool.query("SELECT * FROM users");
    res.json(result.rows);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// 📌 Tạo user mới
const createUser = async (req, res) => {
  const { id, email, name, farmCount, forestCoverage, password, role } = req.body;

  if (!name || name.trim() === "") {
    return res
      .status(400)
      .json({ message: "Tên không được để trống hoặc chỉ chứa khoảng trắng" });
  }

  try {
    const result = await pool.query(
      `INSERT INTO users 
        (id, email, name, farm_count, forest_coverage, password, role, created_at) 
       VALUES ($1, $2, $3, $4, $5, $6, $7, NOW()) 
       RETURNING *`,
      [id, email, name.trim(), farmCount || 0, forestCoverage || 0, password, role]
    );

    res.status(201).json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// 📌 Lấy user theo email
// controllers/userController.js
const getUserByEmail = async (req, res) => {
  try {
    const { email } = req.params;
    const result = await pool.query(
      "SELECT * FROM users WHERE LOWER(email) = LOWER($1) LIMIT 1",
      [email.trim()]
    );

    if (result.rows.length === 0) {
      console.log(`❌ Không tìm thấy user trong database với email: ${email}`);
      return res.status(404).json({ message: "User not found" });
    }

    res.json(result.rows[0]);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};


module.exports = {
  getUsers,
  createUser,
  getUserByEmail,
};
