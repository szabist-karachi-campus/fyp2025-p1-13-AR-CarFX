const express = require("express");
const { importData, getCars, getCarById } = require("../Controllers/DatasetController");

const router = express.Router();

// Route to import data
router.post("/import", async (req, res) => {
  console.log("route hit");
  try {
    await importData(); // Wait for the import process to finish
    res.status(200).send("Dataset imported successfully!");
  } catch (error) {
    res.status(500).send("Error importing dataset");
  }
});

// Endpoint to fetch all cars
router.get("/cars", async (req, res) => {
  try {
    const cars = await getCars(); // Fetch all cars from MongoDB
    res.status(200).json(cars);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch car details" });
  }
});

// Endpoint to fetch a specific car by ID
router.get("/cars/:id", async (req, res) => {
  try {
    const car = await getCarById(req.params.id); // Fetch car by ID
    if (!car) {
      return res.status(404).json({ error: "Car not found" });
    }
    res.status(200).json(car);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch car details" });
  }
});

module.exports = router;
