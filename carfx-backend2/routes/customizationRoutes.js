const express = require('express');
const router = express.Router();
const customizationController = require('../Controllers/customizationController');

// Save a new customization
router.post('/', customizationController.saveCustomization);

// Fetch customizations by username
router.get('/:username', customizationController.getCustomizationsByUser);
router.delete('/:username/:carModel', customizationController.deleteCustomization);

module.exports = router;


