
const app = require("./app");
const env = require("./config/env");
const logger = require("./config/logger");
const prisma = require("./config/database");

let server;

const startServer = async () => {
  try {
    await prisma.$connect();

    logger.info("Database connected successfully");

    server = app.listen(env.PORT, () => {
      logger.info({
        port: env.PORT,
        environment: env.NODE_ENV,
      }, "Auth Service started");
    });
  } catch (error) {
    logger.fatal({ err: error }, "Auth Service startup failed");
    await prisma.$disconnect();
    process.exit(1);
  }
};

const shutdown = async (signal) => {
  logger.info({ signal }, "Shutdown signal received");

  if (server) {
    await new Promise((resolve) => {
      server.close(resolve);
    });
  }

  await prisma.$disconnect();

  logger.info("Auth Service shutdown completed");
  process.exit(0);
};

process.on("SIGTERM", () => shutdown("SIGTERM"));
process.on("SIGINT", () => shutdown("SIGINT"));

startServer();

module.exports = { startServer };
