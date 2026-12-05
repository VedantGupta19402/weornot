
const logger = require("../config/logger");

const notFoundHandler = (req, res) => {
  res.status(404).json({
    success: false,
    error: {
      code: "ROUTE_NOT_FOUND",
      message: "The requested endpoint does not exist.",
    },
  });
};

const errorHandler = (err, req, res, next) => {
  if (res.headersSent) {
    return next(err);
  }

  logger.error({
    err,
    method: req.method,
    path: req.originalUrl,
    requestId: req.id,
  }, "Gateway request failed");

  const status = Number.isInteger(err.statusCode) &&
    err.statusCode >= 400 &&
    err.statusCode <= 599
    ? err.statusCode
    : 500;

  res.status(status).json({
    success: false,
    error: {
      code: status === 500 ? "INTERNAL_SERVER_ERROR" : (err.code || "REQUEST_ERROR"),
      message: status === 500 ? "An unexpected error occurred." : err.message,
    },
  });
};

module.exports = { notFoundHandler, errorHandler };
