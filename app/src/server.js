import express from "express";

const app = express();
const port = Number(process.env.APP_PORT || 3000);

app.get("/", (_req, res) => {
  res.json({ service: process.env.APP_NAME || "cloud-claw", status: "ok" });
});

app.get("/healthz", (_req, res) => {
  res.status(200).json({ status: "healthy" });
});

app.listen(port, () => {
  console.log(`cloud-claw app listening on ${port}`);
});