import {
  createId,
  formatDate,
  formatMoney,
  monthTotal,
  normalizeState,
  parseAmount,
  workerEndpoint,
  STORAGE_KEY,
  WORKER_URL_KEY
} from "./app-core.js";

const byId = (id) => document.getElementById(id);
const make = (tag, className, text) => {
  const node = document.createElement(tag);
  if (className) {
    node.className = className;
  }
  if (text !== undefined) {
    node.textContent = text;
  }
  return node;
};

const loadState = () => {
  try {
    return normalizeState(JSON.parse(localStorage.getItem(STORAGE_KEY) || "null"));
  } catch {
    return normalizeState(null);
  }
};

let state = loadState();
let editingNoteId = null;
let aiApiKey = "";
const viewNames = ["day", "notes", "health", "finance", "studio"];

function saveState() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch {
    window.alert("Не вдалося зберегти дані в браузері.");
  }
}

function renderDay() {
  byId("notes-count").textContent = String(state.notes.length);
  const latestHealth = [...state.health].sort((a, b) => new Date(b.date) - new Date(a.date))[0];
  const movement = latestHealth ? Number(latestHealth.movementMinutes) || 0 : 0;
  byId("movement-total").textContent = `${movement} хв`;
  byId("month-expenses").textContent = formatMoney(monthTotal(state.expenses));
  byId("finance-total").textContent = formatMoney(monthTotal(state.expenses));
  byId("today-label").textContent = new Intl.DateTimeFormat("uk-UA", {
    weekday: "long",
    day: "numeric",
    month: "long"
  }).format(new Date());
}

function openNoteEditor(note = null) {
  editingNoteId = note?.id || null;
  byId("note-form-title").textContent = note ? "Редагувати нотатку" : "Нова нотатка";
  byId("note-title").value = note?.title || "";
  byId("note-body").value = note?.body || "";
  byId("note-form").hidden = false;
  byId("note-title").focus();
}

function closeNoteEditor() {
  editingNoteId = null;
  byId("note-form").reset();
  byId("note-form").hidden = true;
}

function renderNotes() {
  const list = byId("notes-list");
  list.replaceChildren();
  const notes = [...state.notes].sort((a, b) => new Date(b.updatedAt) - new Date(a.updatedAt));
  byId("notes-empty").hidden = notes.length > 0;

  notes.forEach((note) => {
    const card = make("article", "card item-card");
    const header = make("header");
    const titleBlock = make("div");
    titleBlock.append(
      make("h2", "", note.title || "Без назви"),
      make("p", "item-meta", formatDate(note.updatedAt || note.createdAt))
    );
    const actions = make("div", "item-actions");
    const editButton = make("button", "icon-button", "✏️");
    editButton.type = "button";
    editButton.setAttribute("aria-label", "Редагувати нотатку");
    editButton.addEventListener("click", () => openNoteEditor(note));
    const deleteButton = make("button", "icon-button", "🗑️");
    deleteButton.type = "button";
    deleteButton.setAttribute("aria-label", "Видалити нотатку");
    deleteButton.addEventListener("click", () => deleteItem("notes", note.id, "Видалити цю нотатку?"));
    actions.append(editButton, deleteButton);
    header.append(titleBlock, actions);
    card.append(header, make("p", "note-body", note.body || "Без тексту"));
    list.append(card);
  });
}

function renderHealth() {
  const list = byId("health-list");
  list.replaceChildren();
  const entries = [...state.health].sort((a, b) => new Date(b.date) - new Date(a.date));
  byId("health-empty").hidden = entries.length > 0;

  entries.forEach((entry) => {
    const card = make("article", "card item-card");
    const header = make("header");
    const titleBlock = make("div");
    titleBlock.append(
      make("h2", "", formatDate(entry.date)),
      make("p", "item-meta", entry.mood || "")
    );
    const actions = make("div", "item-actions");
    const deleteButton = make("button", "icon-button", "🗑️");
    deleteButton.type = "button";
    deleteButton.setAttribute("aria-label", "Видалити запис здоров'я");
    deleteButton.addEventListener("click", () => deleteItem("health", entry.id, "Видалити цей запис здоров'я?"));
    actions.append(deleteButton);
    header.append(titleBlock, actions);
    const stats = make("div", "stats-inline");
    stats.append(
      make("span", "", `💧 ${Number(entry.waterGlasses) || 0} склянок`),
      make("span", "", `⚡️ ${Number(entry.movementMinutes) || 0} хв руху`)
    );
    card.append(header, stats);
    list.append(card);
  });
}

function renderExpenses() {
  const list = byId("expense-list");
  list.replaceChildren();
  const expenses = [...state.expenses].sort((a, b) => new Date(b.date) - new Date(a.date));
  byId("expenses-empty").hidden = expenses.length > 0;

  expenses.forEach((expense) => {
    const card = make("article", "card item-card");
    const header = make("header");
    const titleBlock = make("div");
    titleBlock.append(
      make("h2", "", expense.title || "Без назви"),
      make("p", "item-meta", `${expense.category || "Інше"} • ${formatDate(expense.date)}`)
    );
    const actions = make("div", "item-actions");
    actions.append(make("span", "item-amount", formatMoney(expense.amount)));
    const deleteButton = make("button", "icon-button", "🗑️");
    deleteButton.type = "button";
    deleteButton.setAttribute("aria-label", "Видалити витрату");
    deleteButton.addEventListener("click", () => deleteItem("expenses", expense.id, "Видалити цю витрату?"));
    actions.append(deleteButton);
    header.append(titleBlock, actions);
    card.append(header);
    list.append(card);
  });
}

function renderAll() {
  renderDay();
  renderNotes();
  renderHealth();
  renderExpenses();
}

function deleteItem(collection, id, message) {
  if (!window.confirm(message)) {
    return;
  }
  state[collection] = state[collection].filter((item) => item.id !== id);
  saveState();
  renderAll();
}

function showView(view) {
  const target = viewNames.includes(view) ? view : "day";
  viewNames.forEach((name) => {
    document.querySelector(`[data-view-panel="${name}"]`).hidden = name !== target;
  });
  document.querySelectorAll(".tab").forEach((tab) => {
    tab.classList.toggle("active", tab.dataset.go === target);
  });
  if (window.location.hash !== `#${target}`) {
    try {
      window.history.replaceState(null, "", `#${target}`);
    } catch {}
  }
  window.scrollTo(0, 0);
}

function showAIError(message) {
  const errorNode = byId("ai-error");
  errorNode.textContent = message;
  errorNode.hidden = false;
}

async function generateCode(event) {
  event.preventDefault();
  byId("ai-error").hidden = true;
  byId("ai-output-card").hidden = true;
  byId("copy-code").hidden = true;
  aiApiKey = byId("ai-api-key").value;

  let endpoint;
  try {
    endpoint = workerEndpoint(byId("worker-url").value);
  } catch {
    showAIError("Вкажи коректну HTTPS-адресу Worker.");
    return;
  }

  const prompt = byId("ai-prompt").value.trim();
  if (!prompt) {
    showAIError("Опиши, який віджет потрібен.");
    return;
  }
  if (!aiApiKey) {
    showAIError("Введи API key. Він не зберігається після перезавантаження сторінки.");
    return;
  }

  try {
    localStorage.setItem(WORKER_URL_KEY, byId("worker-url").value.trim());
  } catch {}

  const button = byId("generate-button");
  button.disabled = true;
  button.textContent = "Генерую…";
  try {
    const response = await fetch(endpoint, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${aiApiKey}`,
        "Content-Type": "application/json",
        "Accept": "application/json"
      },
      body: JSON.stringify({ prompt })
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      throw new Error(data.error || `Worker відповів помилкою ${response.status}.`);
    }
    if (typeof data.code !== "string" || !data.code.trim()) {
      throw new Error("Worker повернув порожній код.");
    }
    byId("ai-output").textContent = data.code;
    byId("ai-output-card").hidden = false;
    byId("copy-code").hidden = false;
  } catch (error) {
    showAIError(error instanceof TypeError
      ? "Не вдалося зв’язатися з Worker. Перевір URL і інтернет."
      : error.message);
  } finally {
    button.disabled = false;
    button.textContent = "Згенерувати код";
  }
}

document.querySelectorAll("[data-go]").forEach((button) => {
  button.addEventListener("click", () => showView(button.dataset.go));
});
window.addEventListener("hashchange", () => showView(window.location.hash.slice(1)));

byId("new-note-button").addEventListener("click", () => openNoteEditor());
byId("cancel-note").addEventListener("click", closeNoteEditor);
byId("note-form").addEventListener("submit", (event) => {
  event.preventDefault();
  const title = byId("note-title").value.trim();
  const body = byId("note-body").value.trim();
  if (!title && !body) {
    return;
  }
  const now = new Date().toISOString();
  if (editingNoteId) {
    const note = state.notes.find((item) => item.id === editingNoteId);
    if (note) {
      note.title = title || "Без назви";
      note.body = body;
      note.updatedAt = now;
    }
  } else {
    state.notes.push({
      id: createId(),
      title: title || "Без назви",
      body,
      createdAt: now,
      updatedAt: now
    });
  }
  saveState();
  closeNoteEditor();
  renderAll();
});

byId("health-form").addEventListener("submit", (event) => {
  event.preventDefault();
  const form = event.currentTarget;
  const water = Number(byId("health-water").value);
  const movement = Number(byId("health-movement").value);
  if (!Number.isFinite(water) || !Number.isFinite(movement)) {
    return;
  }
  state.health.push({
    id: createId(),
    date: new Date().toISOString(),
    waterGlasses: Math.min(20, Math.max(0, Math.round(water))),
    movementMinutes: Math.min(600, Math.max(0, Math.round(movement))),
    mood: byId("health-mood").value
  });
  saveState();
  form.reset();
  renderAll();
});

byId("expense-form").addEventListener("submit", (event) => {
  event.preventDefault();
  const form = event.currentTarget;
  const title = byId("expense-title").value.trim();
  const amount = parseAmount(byId("expense-amount").value);
  if (!title || amount === null) {
    window.alert("Вкажи назву й коректну невід'ємну суму.");
    return;
  }
  state.expenses.push({
    id: createId(),
    title,
    amount,
    category: byId("expense-category").value,
    date: new Date().toISOString()
  });
  saveState();
  form.reset();
  renderAll();
});

try {
  byId("worker-url").value = localStorage.getItem(WORKER_URL_KEY) || "";
} catch {}
byId("worker-url").addEventListener("change", () => {
  try {
    localStorage.setItem(WORKER_URL_KEY, byId("worker-url").value.trim());
  } catch {}
});
byId("ai-api-key").addEventListener("input", (event) => {
  aiApiKey = event.target.value;
});
byId("ai-form").addEventListener("submit", generateCode);
byId("copy-code").addEventListener("click", async () => {
  try {
    await navigator.clipboard.writeText(byId("ai-output").textContent);
    byId("copy-code").textContent = "Скопійовано";
    window.setTimeout(() => {
      byId("copy-code").textContent = "Копіювати";
    }, 1500);
  } catch {
    showAIError("Не вдалося скопіювати автоматично. Виділи код вручну.");
  }
});

if ("serviceWorker" in navigator && window.location.protocol === "https:") {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("./sw.js").catch(() => {});
  });
}

renderAll();
showView(window.location.hash.slice(1) || "day");
