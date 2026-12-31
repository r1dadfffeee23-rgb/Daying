# Daying web architecture

## Data flow

```text
iPad Safari / installable PWA
├── localStorage: notes, health check-ins, expenses
├── localStorage: non-secret Worker URL
├── page memory only: Cloudflare API key
└── AI Studio
    └── HTTPS POST /api/ai/generate-widget
        └── Cloudflare Worker
            └── Workers AI
                └── SwiftUI widget code
```

The service worker caches only the static app shell. It does not cache AI requests or private application data.

## Local data

`localStorage` key `daying.data.v1` contains:

- `notes`: id, title, body, createdAt, updatedAt.
- `health`: id, date, waterGlasses, movementMinutes, mood.
- `expenses`: id, title, amount, category, date.

There is no cloud sync. Clearing browser data removes this information.

## AI endpoint

`POST /api/ai/generate-widget` requires:

```text
Authorization: Bearer <DAYING_API_KEY>
Content-Type: application/json
```

Request body:

```json
{"prompt":"A compact dark widget with a neon green accent"}
```

Successful response:

```json
{"code":"...","model":"..."}
```

The Worker strips markdown code fences before returning Swift code. `GET /health` is public and returns only `{"ok":true}`.

## Security

- `DAYING_API_KEY` is a Cloudflare secret, never a repository value.
- The PWA keeps the key only in page memory and does not write it to `localStorage`.
- Browser JavaScript can still read a key entered into the page; for public multi-user use, put the Worker behind Cloudflare Access.
- AI errors return generic messages and do not expose internals.
- Private notes, health, and finance data are never sent to the Worker.

## Visual system

The PWA uses a near-black background, neon green accents, translucent cards, gradients and shadows. These create a 3D illusion without native 3D frameworks.
