const mongoose = require("mongoose");

const landSchema = new mongoose.Schema({
  owner: String,
  coordinates: Array,
  area: Number,
  forestType: String,
  isApproved: {
    type: Boolean,
    default: false,
  },
});

module.exports = mongoose.model("Land", landSchema);
