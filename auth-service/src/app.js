
const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const cookieParser = require("cookie-parser");
const rateLimit = require("express-rate-limit");
const pinoHttp = require("pino-http");
const crypto = require("node:crypto");

const env = require("./config/env");
const logger = require("./config/logger");
const { notFoundHandler, errorHandler } = require("./middleware/error-handler");
const authRoutes = require("./routes/auth.routes");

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
  genReqId: (req) => {
    return req.headers["x-request-id"] || crypto.randomUUID();
  },
}));

app.use(express.json({ limit: "10kb" }));
app.use(express.urlencoded({ extended: false, limit: "10kb" }));
app.use(cookieParser());

app.use("/api", rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 100,
  standardHeaders: "draft-8",
  legacyHeaders: false,
  message: {
    success: false,
    error: {
      code: "RATE_LIMIT_EXCEEDED",
      message: "Too many requests. Please try again later.",
    },
  },
}));

app.get("/health", (req, res) => {
  res.status(200).json({
    success: true,
    service: "auth-service",
    status: "healthy",
    timestamp: new Date().toISOString(),
  });
});
app.use("/api/v1/auth", authRoutes);
app.use(notFoundHandler);
app.use(errorHandler);

module.exports = app;
