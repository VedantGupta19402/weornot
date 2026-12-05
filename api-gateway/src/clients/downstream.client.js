
const env = require("../config/env");
//requesrdownstream->Generic HTTP communication with another backend service
//502 error	Indicates the downstream service is unavailable
//504 error	Indicates the downstream service timed out

const requestDownstream = async ({
  serviceUrl,
  path,
  method = "GET",
  headers = {},
  body,
}) => {
  const url = new URL(path, serviceUrl);

  let response;

  try {
    response = await fetch(url, {
      method,
      headers: {
        ...headers,
      },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: AbortSignal.timeout(env.DOWNSTREAM_TIMEOUT_MS),
    });
  } catch (error) {
    if (error.name === "TimeoutError" || error.name === "AbortError") {
      const timeoutError = new Error("Downstream service timed out");
      timeoutError.statusCode = 504;
      timeoutError.code = "DOWNSTREAM_TIMEOUT";
      throw timeoutError;
    }

    const connectionError = new Error("Downstream service unavailable");
    connectionError.statusCode = 502;
    connectionError.code = "DOWNSTREAM_UNAVAILABLE";
    throw connectionError;
  }

  const contentType = response.headers.get("content-type") || "";
  let responseBody;

  if (contentType.includes("application/json")) {
    responseBody = await response.json();
  } else {
    responseBody = await response.text();
  }

  return {
    status: response.status,
    body: responseBody,
    headers: {
      contentType,
      setCookie: response.headers.getSetCookie?.() || [],
    },
  };
};

const callAuthService = async (options) => {
  return requestDownstream({
    ...options,
    serviceUrl: env.AUTH_SERVICE_URL,
  });
};

module.exports = {
  requestDownstream,
  callAuthService,
};
