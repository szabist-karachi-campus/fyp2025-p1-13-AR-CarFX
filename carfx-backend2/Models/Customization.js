const mongoose = require('mongoose');

const customizationSchema = new mongoose.Schema({
  username: { type: String, required: true },
  carModel: { type: String, required: true },
  paintColor: { type: String, required: true },
  rimName: { type: String, required: true },
  rimFilePath: { type: String, required: true },
  spoilerName: { type: String, required: true },
  spoilerFilePath: { type: String, required: true },
  timestamp: { type: Date, default: Date.now },
});


module.exports = mongoose.model('Customization', customizationSchema);
