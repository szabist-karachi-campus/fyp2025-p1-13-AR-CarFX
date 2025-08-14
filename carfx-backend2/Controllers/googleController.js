const jwt = require("jsonwebtoken");
const User = require("../Models/User");
const admin = require("../utils/firebaseAdmin"); // <-- Firebase Admin

exports.googleLogin = async (req, res) => {
  const { idToken } = req.body;

  try {
    // 1. Verify the ID token using Firebase Admin
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    const email = decodedToken.email;
    const name = decodedToken.name || "";
    const username = name.replace(/\s+/g, "").toLowerCase();

    // 2. Check or create the MongoDB user
    let user = await User.findOne({ email });

    if (!user) {
      user = new User({
        firstName: name.split(" ")[0] || "",
        lastName: name.split(" ")[1] || "",
        email,
        username,
        password: "", // No password for Google users
        isGoogleUser: true,
      });

      await user.save();
    }

    // 3. Generate JWT token
    const token = jwt.sign({ userId: user._id }, "your-secret-key", {
      expiresIn: "1h",
    });

    // 4. Respond with user data
    res.status(200).json({
      message: "Google login successful",
      token,
      username: user.username,
      email: user.email,
    });
  } catch (error) {
    console.error("Firebase Google Login Error:", error);
    res.status(401).json({ message: "Invalid or expired Google token" });
  }
};
