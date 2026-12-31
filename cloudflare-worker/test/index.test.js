import test from "node:test";
import assert from "node:assert/strict";
import worker from "../src/index.js";

const makeEnv = () => ({
  DAYING_API_KEY: "test-only-key",
  AI_MODEL: "test-model",
  AI: {
    run: async () => ({ response: "```swift\nstruct DayingWidget: Widget { }\n```" })
  }
});

const makeRequest = (path, options = {}) => new Request(`https://daying.test${path}`, options);

const authorizedHeaders = {
  "Authorization": "Bearer test-only-key",
  "Content-Type": "application/json"
};

test("health endpoint is public", async () => {
  const response = await worker.fetch(makeRequest("/health"), makeEnv());
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { ok: true });
});

test("CORS preflight is supported", async () => {
  const response = await worker.fetch(makeRequest("/api/ai/generate-widget", { method: "OPTIONS" }), makeEnv());
  assert.equal(response.status, 204);
  assert.equal(response.headers.get("access-control-allow-headers"), "Authorization, Content-Type");
});

test("generation requires configuration", async () => {
  const env = makeEnv();
  delete env.DAYING_API_KEY;
  const response = await worker.fetch(makeRequest("/api/ai/generate-widget", {
    method: "POST",
    headers: authorizedHeaders,
    body: JSON.stringify({ prompt: "Widget" })
  }), env);
  assert.equal(response.status, 503);
});

test("generation requires a bearer token", async () => {
  const response = await worker.fetch(makeRequest("/api/ai/generate-widget", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ prompt: "Widget" })
  }), makeEnv());
  assert.equal(response.status, 401);
});

test("generation validates the prompt", async () => {
  const response = await worker.fetch(makeRequest("/api/ai/generate-widget", {
    method: "POST",
    headers: authorizedHeaders,
    body: JSON.stringify({})
  }), makeEnv());
  assert.equal(response.status, 400);
  assert.deepEqual(await response.json(), { error: "prompt is required" });
});

test("generation rejects a null JSON body", async () => {
  const response = await worker.fetch(makeRequest("/api/ai/generate-widget", {
    method: "POST",
    headers: authorizedHeaders,
    body: "null"
  }), makeEnv());
  assert.equal(response.status, 400);
  assert.deepEqual(await response.json(), { error: "prompt is required" });
});

test("generation returns raw Swift code", async () => {
  const response = await worker.fetch(makeRequest("/api/ai/generate-widget", {
    method: "POST",
    headers: authorizedHeaders,
    body: JSON.stringify({ prompt: "A dark widget with a green accent" })
  }), makeEnv());
  assert.equal(response.status, 200);
  const body = await response.json();
  assert.equal(body.model, "test-model");
  assert.match(body.code, /struct DayingWidget/);
  assert.doesNotMatch(body.code, /```/);
});

test("AI failures do not expose internals", async () => {
  const env = makeEnv();
  env.AI.run = async () => {
    throw new Error("private failure");
  };
  const response = await worker.fetch(makeRequest("/api/ai/generate-widget", {
    method: "POST",
    headers: authorizedHeaders,
    body: JSON.stringify({ prompt: "Widget" })
  }), env);
  assert.equal(response.status, 502);
  assert.deepEqual(await response.json(), { error: "AI generation failed" });
});
