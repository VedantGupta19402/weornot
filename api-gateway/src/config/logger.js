
const pino = require("pino");
const env = require("./env");

const logger = pino({
  level: env.LOG_LEVEL,
  redact: {
    paths: [
      "req.headers.authorization",
      "req.headers.cookie",
      "password",
      "refreshToken",
      "token",
    ],
    censor: "[REDACTED]",
  },
  base: {
    service: "api-gateway",
    environment: env.NODE_ENV,
  },
  timestamp: pino.stdTimeFunctions.isoTime,
});

module.exports = logger;
