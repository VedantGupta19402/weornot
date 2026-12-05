
const express = require("express");
const { callAuthService } = require("../clients/downstream.client");

const router = express.Router();

const forwardToAuthService = async (req, res) => {
  const headers = {
    "x-request-id": req.id,
  };

  if (req.headers["content-type"]) {
    headers["content-type"] = req.headers["content-type"];
  }

  if (req.headers.authorization) {
    headers.authorization = req.headers.authorization;
  }

  if (req.headers.cookie) {
    headers.cookie = req.headers.cookie;
  }

  const result = await callAuthService({
    path: req.originalUrl,
    method: req.method,
    headers,
    body: req.body,
  });

  if (result.headers.setCookie.length > 0) {
    res.setHeader("Set-Cookie", result.headers.setCookie);
  }

  if (result.headers.contentType) {
    res.setHeader("Content-Type", result.headers.contentType);
  }

  if (typeof result.body === "object" && result.body !== null) {
    return res.status(result.status).json(result.body);
  }

  return res.status(result.status).send(result.body);
};

router.post("/register", forwardToAuthService);
router.post("/login", forwardToAuthService);
router.post("/refresh", forwardToAuthService);
router.post("/logout", forwardToAuthService);

module.exports = router;
