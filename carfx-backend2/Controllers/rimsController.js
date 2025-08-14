const Rim = require("../Models/Rim");
const fs = require("fs");
const csv = require("csv-parser");

const importData = async () => {
  const dataset = [];
  const promises = [];
  console.log("Starting rims importData...");

  return new Promise((resolve, reject) => {
    const filePath = "./data/Rims.csv";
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

        const rimData = {
          rimName: row.rimName,
          rimFilePath: row.rimFilePath,
        };

        console.log("Mapped rimData:", rimData);
         console.log("typeof Rim:", typeof Rim);
            console.log("Rim.findOne:", Rim.findOne);

        promises.push(
          (async () => {
            const existingRim = await Rim.findOne({
              rimName: rimData.rimName,
            });

            if (!existingRim) {
              console.log("New rim found, adding to dataset:", rimData.rimName);
              dataset.push(rimData);
            } else {
              console.log("Rim already exists in the database:", rimData.rimName);
            }
           

          })()
        );
      })
      .on("end", async () => {
        try {
          console.log("CSV processing completed. Waiting for all promises...");
          await Promise.all(promises);
          console.log("All promises resolved. Dataset size:", dataset.length);

          if (dataset.length > 0) {
            await Rim.insertMany(dataset);
            console.log(`${dataset.length} rims imported successfully!`);
          } else {
            console.log("No new rims to import. All rims already exist.");
          }
          resolve();
        } catch (error) {
          console.error("Error importing rims dataset into MongoDB:", error);
          reject(error);
        }
      })
      .on("error", (error) => {
        console.error("Error reading rims CSV file:", error);
        reject(error);
      });
  });
};

const getAllRims = async () => {
  try {
    const rims = await Rim.find();
    return rims;
  } catch (error) {
    console.error("Error fetching rims:", error);
    throw error;
  }
};

const getRimById = async (id) => {
  try {
    const rim = await Rim.findById(id);
    return rim;
  } catch (error) {
    console.error("Error fetching rim by ID:", error);
    throw error;
  }
};

module.exports = { importData, getAllRims, getRimById };
