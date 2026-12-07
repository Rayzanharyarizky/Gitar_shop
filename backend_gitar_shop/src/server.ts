import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import swaggerUi from "swagger-ui-express";
import apiRoutes from "./routes/api";
import { swaggerSpec } from "./docs/swaggerSpec";


dotenv.config();
const app = express();

// Endpoint root (https://toko-gitar-4lva.vercel.app/)
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "GitarMart REST API is Running (UMKM Toko Gitar)",
    version: "1.0.0",
    endpoints: "/api/guitars",
    author: "Rayzan Siregarip - SMK Taruna Bhakti"
  });
});

// Opsional: supaya /api juga menampilkan status yang sama
app.get("/api", (req, res) => {
  res.json({
    success: true,
    message: "GitarMart REST API is Running (UMKM Toko Gitar)",
    version: "1.0.0",
    endpoints: "/api/guitars",
    author: "Rayzan Siregarip - SMK Taruna Bhakti"
  });
});

app.set("json spaces", 2);

app.use(cors());
app.use(express.json());

app.use("/api/docs", swaggerUi.serve, swaggerUi.setup(swaggerSpec));

// Routes Utama
app.use("/api", apiRoutes);

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => {
  console.log(`Server berjalan di http://localhost:${PORT}`);
});
