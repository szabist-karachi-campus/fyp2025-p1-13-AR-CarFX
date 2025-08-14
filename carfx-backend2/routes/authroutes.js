const express = require('express');
const router = express.Router();
const authController = require('../Controllers/authController');
const { googleLogin } = require("../Controllers/googleController");

const { signup, login, sendOtp, verifyOtp, changePassword, regenerateOtp, changeUsername, changeEmail } = authController;

// Routes
router.post("/google-login", googleLogin);
router.post('/signup', signup);
router.post('/login', login);
router.post('/regenerate-otp', regenerateOtp);
router.post('/send-otp', sendOtp);
router.post('/verify-otp', verifyOtp);
router.post('/changepassword', changePassword);
router.post('/changeemail', changeEmail);
router.post('/changeusername', changeUsername);

module.exports = router;
