const pool = require("../db");
const turf = require('@turf/turf');

const getAllLands = async (req, res, next) => {
  try {
    const result = await pool.query("SELECT * FROM land_requests ORDER BY created_at DESC");
    res.json(result.rows);
  } catch (err) {
    console.error("Error in getAllLands:", err);
    next(err);
  }
};

const getLandById = async (req, res, next) => {
  try {
    const { id } = req.params;
    if (!id || typeof id !== "string" || !/^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/.test(id)) {
      return res.status(400).json({ message: "ID không hợp lệ, phải là UUID." });
    }
    const result = await pool.query(
      "SELECT * FROM land_requests WHERE id = $1",
      [id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ message: "Vùng đất không tồn tại." });
    }

    const land = result.rows[0];
    land.polygon_points = JSON.parse(land.polygon_points);

    // Lấy dữ liệu rừng từ bảng forest_polygons
    const forestResult = await pool.query("SELECT polygon_points FROM forest_polygons");
    const forestPolygons = forestResult.rows.map(row => JSON.parse(row.polygon_points));

    // Tính giao cắt sử dụng turf.js
    let intersectionPolygon = null;
    let intersectionArea = 0.0;
    const landPolygon = turf.polygon([land.polygon_points.map(p => [p[0], p[1]])]); // [lng, lat]

    if (forestPolygons.length > 0) {
      for (let forestPoly of forestPolygons) {
        const forestPolygon = turf.polygon([forestPoly.map(p => [p[0], p[1]])]);
        const intersection = turf.intersect(landPolygon, forestPolygon);

        if (intersection) {
          intersectionPolygon = intersection.geometry.coordinates[0].map(p => [p[1], p[0]]); // Chuyển [lng, lat] sang [lat, lng]
          intersectionArea = turf.area(intersection) / 10000; // m² -> ha
          break; // Lấy giao cắt đầu tiên
        }
      }
    } else {
      console.log("Không có dữ liệu rừng để tính giao cắt.");
    }

    // Thêm dữ liệu giao cắt và rừng vào response
    land.intersectionPolygon = intersectionPolygon ? JSON.stringify(intersectionPolygon) : null;
    land.intersection_area = intersectionArea;
    land.forestPolygons = forestPolygons.map(poly => JSON.stringify(poly)); // Chuyển sang chuỗi JSON

    res.json(land);
  } catch (err) {
    console.error("Error in getLandById:", err);
    next(err);
  }
};

const submitLandRequest = async (req, res, next) => {
  try {
    const {
      name, user_id, area, polygon_points, forest_type, status,
      region_name, user_email, location, cultivation_time,
      start_date, end_date, background_image
    } = req.body;

    console.log('📥 Received body:', req.body);

    if (!name || !user_id || !area || !polygon_points || !status) {
      return res.status(400).json({ message: 'Thiếu thông tin bắt buộc' });
    }

    let parsedPolygonPoints = polygon_points;
    if (typeof polygon_points === 'object') {
      parsedPolygonPoints = JSON.stringify(polygon_points);
    } else if (typeof polygon_points !== 'string') {
      return res.status(400).json({ message: 'polygon_points phải là chuỗi JSON' });
    }

    const result = await pool.query(
      `INSERT INTO land_requests (
        name, user_id, area, polygon_points, forest_type, status, region_name,
        user_email, location, cultivation_time, start_date, end_date, background_image
      ) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) RETURNING *`,
      [
        name, user_id, area, parsedPolygonPoints,
        forest_type || null, status,
        region_name || name, user_email || null,
        location || null, cultivation_time || null,
        start_date || null, end_date || null,
        background_image || null
      ]
    );

    res.status(201).json({
      message: "Gửi yêu cầu thành công",
      land: result.rows[0],
    });
  } catch (err) {
    console.error("Error in submitLandRequest:", err);
    next(err);
  }
};

const updateLandStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    if (!['approved', 'rejected', 'pending'].includes(status)) {
      return res.status(400).json({ message: 'Trạng thái không hợp lệ' });
    }

    const result = await pool.query(
      'UPDATE land_requests SET status = $1 WHERE id = $2 RETURNING *',
      [status, id]
    );

    if (result.rowCount === 0) {
      return res.status(404).json({ message: 'Không tìm thấy vùng đất' });
    }

    res.json(result.rows[0]);
  } catch (err) {
    console.error("Error in updateLandStatus:", err);
    next(err);
  }
};

module.exports = { getAllLands, getLandById, submitLandRequest, updateLandStatus };