require("dotenv").config();
const express = require("express");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(express.json());

// Import route
const userRoutes = require("./routes/userRoutes");
const landRoutes = require("./routes/landRoutes");

// Use route
app.use("/users", userRoutes);
app.use("/land-requests", landRoutes);

// Middleware xử lý lỗi nếu có
const { errorHandler } = require("./middlewares/errorMiddleware");
app.use(errorHandler);

// Start server
const PORT = process.env.PORT || 3001; // Thay 3000 thành 3001 để khớp với Flutter
app.listen(PORT, () => {
  console.log(`✅ Server is running at http://localhost:${PORT}`);
});