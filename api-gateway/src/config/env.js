
const { z } = require("zod");
const dotenv = require("dotenv");

dotenv.config();

const envSchema = z.object({
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
  PORT: z.coerce.number().int().positive().default(8000),
  LOG_LEVEL: z.enum(["fatal", "error", "warn", "info", "debug", "trace", "silent"]).default("info"),
  FRONTEND_ORIGIN: z.string().url().default("http://localhost:3000"),
  AUTH_SERVICE_URL: z.string().url().default("http://localhost:8001"),
  DOWNSTREAM_TIMEOUT_MS: z.coerce.number().int().positive().default(5000),
});

const result = envSchema.safeParse(process.env);

if (!result.success) {
  console.error("Invalid environment configuration:", result.error.flatten().fieldErrors);
  process.exit(1);
}

module.exports = Object.freeze(result.data);
