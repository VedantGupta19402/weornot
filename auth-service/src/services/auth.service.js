// Check existing account: queries PostgreSQL for the email.
// Hash password: Argon2id converts the password into a secure hash. We never store the original password.
// Create user: Prisma inserts the user into the users table.
// Return safe data: the response excludes passwordHash.

const argon2 = require("argon2");
const prisma = require("../config/database");
const {generateAccessToken,generateRefreshToken,} = require("../utils/jwt");

const crypto = require("crypto");
const registerUser = async ({
  fullName,
  email,
  password,
  contactNumber,
  address,
}) => {
  const existingUser = await prisma.user.findUnique({
    where: { email },
    select: { id: true },
  });

  if (existingUser) {
    const error = new Error("An account with this email already exists");
    error.statusCode = 409;
    throw error;
  }

  const passwordHash = await argon2.hash(password, {
    type: argon2.argon2id,
    memoryCost: 19456,
    timeCost: 2,
    parallelism: 1,
  });

  try {
    return await prisma.user.create({
      data: {
        fullName,
        email,
        passwordHash,
        contactNumber,
        address,
      },
      select: {
        id: true,
        fullName: true,
        email: true,
        contactNumber: true,
        address: true,
        createdAt: true,
      },
    });
  } catch (error) {
    if (error.code === "P2002") {
      const conflictError = new Error("An account with this email already exists");
      conflictError.statusCode = 409;
      throw conflictError;
    }

    throw error;
  }
};

const loginUser = async ({ email, password }) => {
  const user = await prisma.user.findUnique({
    where: { email },
  });

  if (!user) {
    const error = new Error("Invalid email or password");
    error.statusCode = 401;
    throw error;
  }

  const passwordMatches = await argon2.verify(
    user.passwordHash,
    password
  );

  if (!passwordMatches) {
    const error = new Error("Invalid email or password");
    error.statusCode = 401;
    throw error;
  }

  const accessToken = generateAccessToken(user);
  const refreshToken = generateRefreshToken(user);

  const tokenHash = crypto
    .createHash("sha256")
    .update(refreshToken)
    .digest("hex");

  const decodedRefreshToken = require("jsonwebtoken").decode(refreshToken);

  await prisma.refreshToken.create({
    data: {
      tokenHash,
      userId: user.id,
      expiresAt: new Date(decodedRefreshToken.exp * 1000),
    },
  });

  return {
    user: {
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      contactNumber: user.contactNumber,
      address: user.address,
    },
    accessToken,
    refreshToken,
  };
};

module.exports = {
  registerUser,
  loginUser,
};
