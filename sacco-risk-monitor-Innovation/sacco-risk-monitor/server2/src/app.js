import express from "express";
import cors from "cors";
import apiRoutes from "./routes/apiRoutes.js";

const app = express();
app.use(cors({ origin: process.env.CLIENT_ORIGIN || "http://localhost:5173" }));
app.use(express.json());
app.use("/api", apiRoutes);
app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({
    success: false,
    message: "Server/database request failed. Check the backend terminal and Oracle settings.",
    detail: process.env.NODE_ENV === "development" ? err.message : undefined,
  });
});
export default app;
