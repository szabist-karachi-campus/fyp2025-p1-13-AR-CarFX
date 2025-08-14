const express = require('express');
const router = express.Router();
const spoilerController = require('../Controllers/spoilerController');

// Import spoilers dataset from CSV
router.post('/import', async (req, res) => {
  try {
    await spoilerController.importSpoilers();
    res.status(200).send('Spoilers imported successfully');
  } catch (error) {
    res.status(500).send('Failed to import spoilers: ' + error.message);
  }
});

// Get all spoilers
router.get('/', async (req, res) => {
  try {
    const spoilers = await spoilerController.getAllSpoilers();
    res.status(200).json(spoilers);
  } catch (error) {
    res.status(500).send('Failed to fetch spoilers: ' + error.message);
  }
});

module.exports = router;
