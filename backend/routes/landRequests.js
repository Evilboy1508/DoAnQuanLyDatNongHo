const express = require("express");
const router = express.Router();
const landController = require("../controllers/landController");

router.get("/", landController.getAllLands);
router.get("/:id", landController.getLandById); // Route để lấy vùng đất theo ID
router.post("/", landController.submitLandRequest); // Route để tạo yêu cầu mới
router.put("/:id", landController.updateLandStatus); // Route để cập nhật trạng thái

module.exports = router;