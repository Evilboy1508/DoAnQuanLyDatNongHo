const express = require("express");
const router = express.Router();
const { getUsers, createUser, getUserByEmail } = require("../controllers/userController");

// 📌 Lấy tất cả users
router.get("/", getUsers);

// 📌 Lấy user theo email
router.get("/email/:email", getUserByEmail);

// 📌 Tạo user mới
router.post("/", createUser);

module.exports = router;
