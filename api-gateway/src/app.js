
const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const cookieParser = require("cookie-parser");
const rateLimit = require("express-rate-limit");
const pinoHttp = require("pino-http");
const crypto = require("node:crypto");

const env = require("./config/env");
const logger = require("./config/logger");
const authRoutes = require("./routes/auth.routes");
const {
  notFoundHandler,
  errorHandler,
} = require("./middleware/error-handler");

const app = express();

app.disable("x-powered-by");

app.use(helmet());

app.use(cors({
  origin: env.FRONTEND_ORIGIN,
  credentials: true,
  methods: ["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
}));

app.use(pinoHttp({
  logger,
  genReqId: () => crypto.randomUUID(),
}));

app.use(express.json({ limit: "10kb" }));
app.use(express.urlencoded({ extended: false, limit: "10kb" }));
app.use(cookieParser());

app.use("/api", rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 100,
  standardHeaders: "draft-8",
  legacyHeaders: false,
}));

app.get("/health", (req, res) => {
  res.status(200).json({
    success: true,
    service: "api-gateway",
    status: "healthy",
    timestamp: new Date().toISOString(),
  });
});

// Authentication proxy routes
app.use("/api/v1/auth", authRoutes);

// Handle unknown routes
app.use(notFoundHandler);

// Handle application errors
app.use(errorHandler);

module.exports = app;
