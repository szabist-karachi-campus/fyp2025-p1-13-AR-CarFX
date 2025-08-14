const Car = require("../Models/Car");
const fs = require("fs");
const csv = require("csv-parser");

// Function to import data from CSV to MongoDB
const importData = async () => {
  const dataset = [];
  const promises = []; // Store async operations here
  console.log("Starting importData...");

  return new Promise((resolve, reject) => {
    const filePath = "./data/Cars.csv";
    console.log("Checking file path:", filePath);

    if (!fs.existsSync(filePath)) {
      console.error("CSV file does not exist at path:", filePath);
      reject(new Error("CSV file not found"));
      return;
    }

    fs.createReadStream(filePath)
      .pipe(csv())
      .on("data", (row) => {
        console.log("Processing row:", row);

        const carData = {
          modelName: row.modelName,
          brand: row.brand,
          year: Number(row.year),
          modelFilePath: row.modelFilePath,
          pictureFilePath: row.pictureFilePath,
          format: row.format,
        };

        console.log("Mapped carData:", carData);

        // Push the promise for processing into the array
        promises.push(
          (async () => {
            const existingCar = await Car.findOne({
              modelName: carData.modelName,
              brand: carData.brand,
              year: carData.year,
            });

            if (!existingCar) {
              console.log("New car found, adding to dataset:", carData.modelName);
              dataset.push(carData); // Add only new cars
            } else {
              console.log("Car already exists in the database:", carData.modelName);
            }
          })()
        );
      })
      .on("end", async () => {
        try {
          console.log("CSV processing completed. Waiting for all promises...");
          await Promise.all(promises); // Wait for all async operations to complete
          console.log("All promises resolved. Dataset size:", dataset.length);

          if (dataset.length > 0) {
            await Car.insertMany(dataset);
            console.log(`${dataset.length} cars imported successfully!`);
          } else {
            console.log("No new cars to import. All cars already exist.");
          }
          resolve();
        } catch (error) {
          console.error("Error importing dataset into MongoDB:", error);
          reject(error);
        }
      })
      .on("error", (error) => {
        console.error("Error reading CSV file:", error);
        reject(error);
      });
  });
};

// Fetch all car details
const getCars = async () => {
  try {
    const cars = await Car.find(); // Fetch all car details from MongoDB
    return cars;
  } catch (error) {
    console.error("Error fetching cars:", error);
    throw error;
  }
};

// Fetch car details by ID
const getCarById = async (id) => {
  try {
    const car = await Car.findById(id); // Fetch specific car by ID
    return car;
  } catch (error) {
    console.error("Error fetching car by ID:", error);
    throw error;
  }
};

module.exports = { importData, getCars, getCarById };
