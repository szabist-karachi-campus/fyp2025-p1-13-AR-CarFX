const mongoose = require("mongoose");

const carSchema = new mongoose.Schema({
  modelName: { type: String, required: true },
  brand: { type: String, required: true },
  year: { type: Number, required: true },
  modelFilePath: { type: String, required: true },
  pictureFilePath: { type: String, required: true },
  format: { type: String, required: true }
});

const Car = mongoose.model("Car", carSchema);

module.exports = Car;
