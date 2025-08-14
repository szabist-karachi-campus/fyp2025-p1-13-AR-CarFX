const mongoose = require("mongoose");

const spoilerSchema = new mongoose.Schema({
  spoilerName: { type: String, required: true },
  spoilerFilePath: { type: String, required: true }, // e.g., /models/rims/rim1.glb
});

const Spoiler = mongoose.model("Spoiler", spoilerSchema);

module.exports = Spoiler;
