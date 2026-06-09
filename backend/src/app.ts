import express from "express";
import swaggerUi from "swagger-ui-express";

import authRoutes from "./modules/auth/auth.routes";
import animalsRoutes from "./modules/animals/animals.routes";
import healthRoutes from "./modules/health/health.routes";
import analyticsRoutes from "./modules/analytics/analytics.routes";
import { openApiSpec } from "./docs/openapi";
import { corsMiddleware } from './middleware/cors';
import analyticsHealthRoutes from "./modules/analytics/analytics-health.routes";

const app = express();

app.use(corsMiddleware);

app.use(express.json());

app.get("/health", (_req, res) => {
  res.json({ status: "ok", service: "agrotech-backend" });
});

// Swagger UI em /docs e JSON cru em /docs/openapi.json
app.use("/docs", swaggerUi.serve, swaggerUi.setup(openApiSpec));
app.get("/docs/openapi.json", (_req, res) => {
  res.json(openApiSpec);
});

app.use("/auth", authRoutes);
app.use("/animals", animalsRoutes);
app.use("/health-records", healthRoutes);
app.use("/analytics", analyticsRoutes);
app.use("/analytics/health", analyticsHealthRoutes);
app.use('/api/analytics', analyticsHealthRoutes);

export default app;

