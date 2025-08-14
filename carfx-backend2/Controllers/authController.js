const User = require('../Models/User');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const nodemailer = require('nodemailer');
const otpGenerator = require('otp-generator');
const otpStore = new Map(); // Temporary in-memory store for OTPs

// Nodemailer setup
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: 'CarFXapp@gmail.com', // Replace with your email
    pass: 'ogtbwkrwuiybiqgr',  // Replace with your app password
  },
});

// Signup function
exports.signup = async (req, res) => {
  const { firstName, lastName, email, phoneNumber, username, password, confirmPassword } = req.body;

  if (password !== confirmPassword) {
    return res.status(400).json({ message: 'Passwords do not match' });
  }

  try {
    // Check if email or username already exists
    const existingUser = await User.findOne({ $or: [{ email }, { username }] });
    if (existingUser) {
      return res.status(400).json({ message: 'Email or Username already exists' });
    }

    // Hash the password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Create and save the new user
    const user = new User({
      firstName,
      lastName,
      email,
      phoneNumber,
      username,
      password: hashedPassword,
    });

    await user.save();
    res.status(201).json({ message: 'User registered successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error registering user', error });
  }
};

// Login function
// Login function (Updated)
exports.login = async (req, res) => {
  const { username, password } = req.body;

  try {
    // Find user by username
    const user = await User.findOne({ username });
    if (!user) {
      return res.status(400).json({ message: 'Incorrect username or password' });
    }

    // Check if password matches
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(400).json({ message: 'Incorrect username or password' });
    }

    // Generate JWT token
    const token = jwt.sign({ userId: user._id }, 'your-secret-key', { expiresIn: '1h' });

    // Return the response with username, email, and token
    res.status(200).json({
      message: 'Login successful',
      token,
      username: user.username,
      email: user.email, // Include email here
    });
  } catch (error) {
    res.status(500).json({ message: 'Error logging in', error });
  }
};


// Custom Numerical OTP Generator
function generateCustomOtp(length) {
  let otp = '';
  for (let i = 0; i < length; i++) {
    otp += Math.floor(Math.random() * 10); // Generate a random number between 0-9
  }
  return otp;
}

// Regenerate OTP function
exports.regenerateOtp = async (req, res) => {
  const { email } = req.body;

  if (!email) {
    return res.status(400).json({ success: false, message: 'Email is required' });
  }

  try {
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    // Check if a recent OTP was already sent
    const storedOtp = otpStore.get(email);
    if (storedOtp && Date.now() < storedOtp.expiry - 3 * 60 * 1000) {
      // Limit regeneration to once every 3 minutes
      return res.status(429).json({
        success: false,
        message: 'OTP already sent. Please wait before requesting again.',
      });
    }

    // Generate a new numerical OTP
    const otp = generateCustomOtp(6); // 6-digit numerical OTP
    const expiry = Date.now() + 10 * 60 * 1000; // OTP valid for 10 minutes
    otpStore.set(email, { otp, expiry });

    const mailOptions = {
      from: 'CarFXapp@gmail.com',
      to: email,
      subject: 'Your New OTP Code',
      text: `Your OTP code is ${otp}. It is valid for 10 minutes.`,
    };

    await transporter.sendMail(mailOptions);

    res.status(200).json({ success: true, message: 'OTP regenerated and sent successfully' });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error regenerating OTP', error: error.message });
  }
};

// Send OTP function
exports.sendOtp = async (req, res) => {
  const { email } = req.body;

  if (!email) {
    return res.status(400).json({ success: false, message: 'Email is required' });
  }

  try {
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    const otp = generateCustomOtp(6); // Generate a 6-digit numerical OTP
    const expiry = Date.now() + 10 * 60 * 1000;
    otpStore.set(email, { otp, expiry });
    const mailOptions = {
      from: 'CarFXapp@gmail.com',
      to: email,
      subject: 'Your OTP Code',
      text: `Your OTP code is ${otp}. It is valid for 10 minutes.`,
    };

    console.log(`Generated OTP: ${otp}`);
    await transporter.sendMail(mailOptions);

    res.status(200).json({ success: true, message: 'OTP sent successfully' });
  } catch (error) {
    res.status(500).json({ success: false, message: 'Error sending OTP', error: error.message });
  }
  console.log('sent ${otp}',)
};
 // Using Map for key-value storage.

exports.storeOtp = (email, otp) => {
  const expiry = Date.now() + 5 * 60 * 1000; // 5 minutes expiry
  otpStore.set(email, { otp: otp.toString(), expiry });
  console.log('Stored OTP:', otpStore.get(email));
};

exports.verifyOtp = async (req, res) => {
  const { email, otp } = req.body;

  console.log('Received email:', email);
  console.log('Received otp:', otp);
  console.log('Stored OTP after generation:', otpStore.get(email));
  console.log('Stored OTP for email:', email, otpStore.get(email));


  try {
    const storedOtp = otpStore.get(email);

    if (!storedOtp || storedOtp.otp !== otp || Date.now() > storedOtp.expiry) {
      console.log('Verification failed');
      return res.status(400).json({ message: 'Invalid or expired OTP' });
    }

    // OTP verified; remove it from the store
    otpStore.delete(email);
    console.log('OTP verified successfully');
    return res.status(200).json({ message: 'OTP verified successfully' });
  } catch (error) {
    console.log('Error verifying OTP:', error);
    return res.status(500).json({ message: 'Error verifying OTP', error });
  }
  
};
  

// Verify OTP function
/*exports.verifyOtp = async (req, res) => {
  const { email, otp } = req.body;

  try {
    console.log('Received email:', email);
    console.log('Received OTP:', otp);

    const storedOtp = otpStore.get(email);
    console.log('Stored OTP:', storedOtp);

    if (!storedOtp) {
      return res.status(400).json({ message: 'OTP not found. Please request a new OTP.' });
    }

    if (storedOtp.otp.toString() !== otp.toString()) {
      console.log('Mismatch OTP:', storedOtp.otp, otp);
      return res.status(400).json({ message: 'Invalid OTP. Please try again.' });
    }

    if (Date.now() > storedOtp.expiry) {
      console.log('Expired OTP:', storedOtp.expiry, Date.now());
      return res.status(400).json({ message: 'OTP has expired. Please request a new OTP.' });
    }

    otpStore.delete(email);
    console.log('OTP verification successful for:', email);
    res.status(200).json({ message: 'OTP verified successfully' });
  } catch (error) {
    console.error('Error verifying OTP:', error);
    res.status(500).json({ message: 'Error verifying OTP', error });
  }
  console.log('Received email:', email);
  console.log('Received otp:', otp);
  console.log('Stored OTP after generation:', otpStore.get(email));
  console.log('Stored OTP for email:', email, otpStore.get(email));
};*/

// Change Password function
exports.changePassword = async (req, res) => {
  const { email, password, confirmPassword } = req.body;

  if (password !== confirmPassword) {
    return res.status(400).json({ message: 'Passwords do not match' });
  }

  try {
    // Find the user by email
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Hash the new password
    const hashedPassword = await bcrypt.hash(password, 10);

    // Update the user's password
    user.password = hashedPassword;
    await user.save();

    res.status(200).json({ message: 'Password changed successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error changing password', error });
  }
};

exports.changeEmail = async (req, res) => {
  const { email, newEmail } = req.body;

  try {
    // Find user by current email
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Check if the new email is already in use
    const emailExists = await User.findOne({ email: newEmail });
    if (emailExists) {
      return res.status(400).json({ message: 'Email already in use' });
    }

    // Update email
    user.email = newEmail;
    await user.save();

    res.status(200).json({ message: 'Email updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error updating email', error });
  }
};

exports.changeUsername = async (req, res) => {
  const { email, newUsername } = req.body;

  try {
    // Find user by email
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Check if the new username is already taken
    const usernameExists = await User.findOne({ username: newUsername });
    if (usernameExists) {
      return res.status(400).json({ message: 'Username already taken' });
    }

    // Update username
    user.username = newUsername;
    await user.save();

    res.status(200).json({ message: 'Username updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Error updating username', error });
  }
};



