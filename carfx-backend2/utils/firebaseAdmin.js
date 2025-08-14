const admin = require("firebase-admin");
const serviceAccount = require("../config/serviceAccountKey.json"); // Make sure this file exists!

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

module.exports = admin;
