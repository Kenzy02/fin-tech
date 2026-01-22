const express = require('express');
const app = express();
const port = process.env.PORT || 8080;

app.get('/', (req, res) => {
  res.json({
    message: "Welcome to FinTech Global Platform API",
    status: "Active",
    environment: process.env.ENVIRONMENT || "development"
  });
});

app.get('/health', (req, res) => {
  res.status(200).json({ status: "UP" });
});

app.listen(port, () => {
  console.log(`API listening on port ${port}`);
});
