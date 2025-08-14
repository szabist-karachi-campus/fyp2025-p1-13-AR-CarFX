const mongoose = require("mongoose");

const rimSchema = new mongoose.Schema({
  rimName: { type: String, required: true },
  rimFilePath: { type: String, required: true }, 
});

const Rim = mongoose.model("Rim", rimSchema);

module.exports = Rim;