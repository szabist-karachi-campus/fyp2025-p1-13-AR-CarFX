const express = require('express');
const router = express.Router();
const rimController = require('../Controllers/rimsController');

// Import rims dataset from CSV
router.post('/import', async (req, res) => {
  try {
    await rimController.importData();
    res.status(200).send('Rims imported successfully');
  } catch (error) {
    res.status(500).send('Failed to import rims: ' + error.message);
  }
  
});

// Get all rims
router.get('/', async (req, res) => {
  try {
    const rims = await rimController.getAllRims();
    res.status(200).json(rims);
  } catch (error) {
    res.status(500).send('Failed to fetch rims: ' + error.message);
  }
});

module.exports = router;
