const express = require("express");
const app = express();
const port = process.env["PORT"] || 3000;

app.get("/", (_req,res) => {
  res.send("Hello from yarn4-modules-nonzero-install");
});

app.listen(port, () => {
  console.log(`yarn4-modules-nonzero-install listening on ${port}`);
});
