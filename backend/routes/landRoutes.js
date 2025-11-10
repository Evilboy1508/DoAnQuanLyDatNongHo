const express = require("express");
const router = express.Router();
const { getAllLands, getLandById, submitLandRequest, updateLandStatus } = require("../controllers/landController");

// Lấy tất cả vùng đất
router.get("/", getAllLands);

// Lấy chi tiết vùng đất theo id
router.get("/:id", getLandById);

// Tạo mới vùng đất
router.post("/", submitLandRequest);

// **Thêm route PATCH để cập nhật trạng thái**
router.patch("/:id", updateLandStatus);

module.exports = router;
