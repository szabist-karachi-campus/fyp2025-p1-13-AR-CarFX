const Spoiler = require("../Models/Spoiler");
const fs = require("fs");
const csv = require("csv-parser");

const importSpoilers = async () => {
  const dataset = [];
  const promises = [];
  const filePath = "./data/Spoilers.csv";

  return new Promise((resolve, reject) => {
    if (!fs.existsSync(filePath)) {
      console.error("CSV file does not exist at:", filePath);
      reject(new Error("CSV file not found"));
      return;
    }

    fs.createReadStream(filePath)
      .pipe(csv())
      .on("data", (row) => {
        const spoilerData = {
          spoilerName: row.spoilerName,
          spoilerFilePath: row.spoilerFilePath,
        };

        promises.push(
          (async () => {
            const existing = await Spoiler.findOne({ spoilerName: spoilerData.spoilerName });
            if (!existing) {
              dataset.push(spoilerData);
            }
          })()
        );
      })
      .on("end", async () => {
        try {
          await Promise.all(promises);
          if (dataset.length > 0) {
            await Spoiler.insertMany(dataset);
            console.log(`${dataset.length} spoilers imported successfully!`);
          } else {
            console.log("No new spoilers to import.");
          }
          resolve();
        } catch (error) {
          console.error("Error importing spoilers:", error);
          reject(error);
        }
      })
      .on("error", (error) => {
        console.error("Error reading CSV:", error);
        reject(error);
      });
  });
};

const getAllSpoilers = async (req, res) => {
  try {
    const spoilers = await Spoiler.find();
    res.status(200).json(spoilers);
  } catch (error) {
    res.status(500).json({ message: "Failed to fetch spoilers", error });
  }
};

const addSpoiler = async (req, res) => {
  try {
    const { spoilerName, spoilerFilePath } = req.body;

    const newSpoiler = new Spoiler({
      spoilerName,
      spoilerFilePath,
    });

    await newSpoiler.save();
    res.status(201).json(newSpoiler);
  } catch (error) {
    res.status(500).json({ message: "Failed to add spoiler", error });
  }
};



module.exports = {
  getAllSpoilers,
  addSpoiler,
  importSpoilers,
};
