const mongoose = require('mongoose');

// Define User Schema
const userSchema = new mongoose.Schema({
  firstName: { type: String, required: false },
  lastName: { type: String, required: false },
  email: { type: String, required: true, unique: true },
  phoneNumber: { type: String }, // optional for Google users
  username: { type: String, required: true, unique: true },
  password: { type: String }, // ⬅️ no longer required
  isGoogleUser: { type: Boolean, default: false }, // ⬅️ optional but helpful
});

// Export User Model
module.exports = mongoose.model('User', userSchema);
