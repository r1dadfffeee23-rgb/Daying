export const STORAGE_KEY = "daying.data.v1";
export const WORKER_URL_KEY = "daying.workerURL";

const objectArray = (value) => Array.isArray(value)
  ? value.filter((item) => item && typeof item === "object")
  : [];

export function createId() {
  if (globalThis.crypto && typeof globalThis.crypto.randomUUID === "function") {
    return globalThis.crypto.randomUUID();
  }
  return `${Date.now().toString(36)}-${Math.random().toString(36).slice(2)}`;
}

export function normalizeState(value) {
  const source = value && typeof value === "object" ? value : {};
  return {
    notes: objectArray(source.notes),
    health: objectArray(source.health),
    expenses: objectArray(source.expenses)
  };
}

export function parseAmount(value) {
  const normalized = String(value ?? "").trim().replace(",", ".");
  if (!normalized) {
    return null;
  }
  const amount = Number(normalized);
  return Number.isFinite(amount) && amount >= 0 ? amount : null;
}

export function monthTotal(expenses, now = new Date()) {
  if (!Array.isArray(expenses)) {
    return 0;
  }
  return expenses.reduce((total, expense) => {
    const date = new Date(expense?.date);
    if (Number.isNaN(date.getTime())) {
      return total;
    }
    if (date.getMonth() !== now.getMonth() || date.getFullYear() !== now.getFullYear()) {
      return total;
    }
    const amount = Number(expense.amount);
    return Number.isFinite(amount) ? total + amount : total;
  }, 0);
}

export function workerEndpoint(workerURL) {
  const base = String(workerURL ?? "").trim();
  if (!base) {
    throw new Error("Worker URL is required");
  }
  const withSlash = base.endsWith("/") ? base : `${base}/`;
  const url = new URL(withSlash);
  if (url.protocol !== "https:") {
    throw new Error("Worker URL must use HTTPS");
  }
  return new URL("api/ai/generate-widget", url).toString();
}

export function formatMoney(amount) {
  return new Intl.NumberFormat("uk-UA", {
    style: "currency",
    currency: "UAH"
  }).format(Number(amount) || 0);
}

export function formatDate(value) {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    return "";
  }
  return new Intl.DateTimeFormat("uk-UA", { dateStyle: "medium" }).format(date);
}
