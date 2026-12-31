import test from "node:test";
import assert from "node:assert/strict";
import {
  monthTotal,
  normalizeState,
  parseAmount,
  workerEndpoint
} from "../web/app-core.js";

test("normalizeState creates safe empty collections", () => {
  assert.deepEqual(normalizeState(null), { notes: [], health: [], expenses: [] });
  assert.deepEqual(normalizeState({ notes: [null, { id: "1" }] }).notes, [{ id: "1" }]);
});

test("parseAmount accepts Ukrainian decimal commas", () => {
  assert.equal(parseAmount("12,50"), 12.5);
  assert.equal(parseAmount("0"), 0);
  assert.equal(parseAmount(""), null);
  assert.equal(parseAmount("-4"), null);
  assert.equal(parseAmount("not-a-number"), null);
});

test("monthTotal includes only the current month", () => {
  const now = new Date(2025, 4, 15, 12);
  const expenses = [
    { date: new Date(2025, 4, 1, 12).toISOString(), amount: 100 },
    { date: new Date(2025, 4, 10, 12).toISOString(), amount: 25.5 },
    { date: new Date(2025, 3, 30, 12).toISOString(), amount: 500 },
    { date: "invalid", amount: 20 }
  ];
  assert.equal(monthTotal(expenses, now), 125.5);
});

test("workerEndpoint builds the generation URL", () => {
  assert.equal(
    workerEndpoint("https://daying-ai.example.workers.dev"),
    "https://daying-ai.example.workers.dev/api/ai/generate-widget"
  );
  assert.equal(
    workerEndpoint("https://daying-ai.example.workers.dev/"),
    "https://daying-ai.example.workers.dev/api/ai/generate-widget"
  );
});

test("workerEndpoint requires HTTPS", () => {
  assert.throws(() => workerEndpoint("http://localhost:8787"), /HTTPS/);
  assert.throws(() => workerEndpoint(""), /required/);
});
