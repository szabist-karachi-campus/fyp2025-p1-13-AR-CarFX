const Customization = require('../Models/Customization');
const Rim = require('../Models/Rim');
const Spoiler = require('../Models/Spoiler');

exports.saveCustomization = async (req, res) => {
  try {
    const {
      username,
      carModel,
      modelName,
      paintColor,
      rimFilePath,
      spoilerFilePath
    } = req.body;

    // Get existing customization if any
    let existing = await Customization.findOne({ username, carModel });

    let updatedFields = {
      username,
      carModel,
      modelName: modelName || carModel,
    };

    // If paintColor provided, update it, else keep previous (or set default)
    updatedFields.paintColor = paintColor || existing?.paintColor || "#ffffff";

    // If new rimFilePath provided, find rim name
    if (rimFilePath) {
      const rim = await Rim.findOne({ rimFilePath });
      if (rim) {
        updatedFields.rimFilePath = rimFilePath;
        updatedFields.rimName = rim.rimName;
      }
    } else if (existing) {
      updatedFields.rimFilePath = existing.rimFilePath;
      updatedFields.rimName = existing.rimName;
    }

    // If new spoilerFilePath provided, find spoiler name
    if (spoilerFilePath) {
      const spoiler = await Spoiler.findOne({ spoilerFilePath });
      if (spoiler) {
        updatedFields.spoilerFilePath = spoilerFilePath;
        updatedFields.spoilerName = spoiler.spoilerName;
      }
    } else if (existing) {
      updatedFields.spoilerFilePath = existing.spoilerFilePath;
      updatedFields.spoilerName = existing.spoilerName;
    }

    // Upsert (update if exists, insert if not)
    const customization = await Customization.findOneAndUpdate(
      { username, carModel },
      updatedFields,
      { new: true, upsert: true }
    );

    res.status(200).json({ message: 'Customization saved successfully', customization });
  } catch (err) {
    console.error("Error saving customization:", err);
    res.status(500).json({ message: 'Error saving customization', error: err });
  }
};

exports.getCustomizationsByUser = async (req, res) => {
  try {
    const { username } = req.params;
    const customizations = await Customization.find({ username });
    res.status(200).json(customizations);
  } catch (err) {
    res.status(500).json({ message: 'Error retrieving customizations', error: err });
  }
};

exports.deleteCustomization = async (req, res) => {
  try {
    const { username, carModel } = req.params;
    const result = await Customization.deleteOne({ username, carModel });

    if (result.deletedCount === 0) {
      return res.status(404).json({ message: 'Customization not found' });
    }

    res.status(200).json({ message: 'Customization deleted successfully' });
  } catch (err) {
    res.status(500).json({ message: 'Error deleting customization', error: err });
  }
};
