// Instead of scattering console.log() throughout your backend, we use one consistent logger.
const pino = require("pino");
const env = require("./env");

const logger = pino({
  level: env.LOG_LEVEL,
  redact: {
    paths: [
      "req.headers.authorization",
      "req.headers.cookie",
      "password",
      "passwordHash",
      "refreshToken",
      "token",
    ],
    censor: "[REDACTED]",
  },
  base: {
    service: "auth-service",
    environment: env.NODE_ENV,
  },
  timestamp: pino.stdTimeFunctions.isoTime,
});

module.exports = logger;
