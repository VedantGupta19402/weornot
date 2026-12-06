
const { z } = require("zod");

const registerSchema = z.object({
  fullName: z
    .string()
    .trim()
    .min(2, "Full name must contain at least 2 characters")
    .max(100, "Full name cannot exceed 100 characters"),

  email: z
    .string()
    .trim()
    .email("Enter a valid email address")
    .max(255, "Email cannot exceed 255 characters")
    .transform((email) => email.toLowerCase()),

  password: z
    .string()
    .min(8, "Password must contain at least 8 characters")
    .max(128, "Password cannot exceed 128 characters"),

  contactNumber: z
    .string()
    .trim()
    .regex(
      /^\+?[\d\s()-]{7,20}$/,
      "Enter a valid contact number"
    ),

  address: z
    .string()
    .trim()
    .min(5, "Address must contain at least 5 characters")
    .max(500, "Address cannot exceed 500 characters"),
});

const loginSchema = z.object({
  email: z
    .string()
    .trim()
    .email("Enter a valid email address")
    .max(255, "Email cannot exceed 255 characters")
    .transform((email) => email.toLowerCase()),

  password: z
    .string()
    .min(1, "Password is required")
    .max(128, "Password cannot exceed 128 characters"),
});


module.exports = {
  registerSchema,
  loginSchema,
};