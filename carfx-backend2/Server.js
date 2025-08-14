const express = require('express');
const bodyParser = require('body-parser');
const mongoose = require('mongoose');
const cors = require('cors');

const authRoutes = require('./routes/authroutes');
const datasetRoutes = require('./routes/DatasetRoutes');
const Rimroutes = require('./routes/Rimroutes');
const Spoilerroutes = require('./routes/Spoilerroutes');
const customizationRoutes = require('./routes/customizationRoutes');

const app = express();

app.use(cors());
app.use(express.json());
app.use("/api/dataset", datasetRoutes);
app.use("/api/Rim", Rimroutes);
app.use("/api/Spoiler", Spoilerroutes);
 app.use('/api/customizations', customizationRoutes);// 1 second delay

app.use('/', authRoutes);

mongoose
  .connect(
    'mongodb+srv://talal:itachi123-@carfx.oyf8g.mongodb.net/?retryWrites=true&w=majority&appName=carfx'
  )
  .then(() => {
    console.log('Conneted to Database');
    app.listen(3000, () => {
      console.log('Server is running on 3000');

      // Add a delay before firing fetch calls
      setTimeout(() => {
        // Import Car dataset
        fetch("http://localhost:3000/api/dataset/import", { method: "POST" })
          .then((res) => res.text())
          .then((text) => console.log("[Car Import]", text))
          .catch((err) => console.error("[Car Import Error]", err));

        // Import Rim dataset
        fetch("http://localhost:3000/api/Rim/import", { method: "POST" })
          .then((res) => res.text())
          .then((text) => console.log("[Rim Import]", text))
          .catch((err) => console.error("[Rim Import Error]", err));

        // Import Spoiler dataset
        fetch("http://localhost:3000/api/Spoiler/import", { method: "POST" })
          .then((res) => res.text())
          .then((text) => console.log("[Spoiler Import]", text))
          .catch((err) => console.error("[Spoiler Import Error]", err));
      }, 1000);
      
      
     
    });
  })
  .catch((e) => {
    console.log('Connection Failed', e);
  });
