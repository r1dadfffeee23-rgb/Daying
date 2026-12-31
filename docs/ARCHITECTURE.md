# Daying architecture

## Data flow

```text
iPad Daying app
├── SwiftData: NoteEntry, HealthEntry, ExpenseEntry
├── Keychain: Cloudflare API key
└── AI Studio
    └── HTTPS POST /api/ai/generate-widget
        └── Cloudflare Worker
            └── Workers AI
                └── SwiftUI widget code
```

Scriptable widget uses `daying://today` to open the Day tab. It does not access SwiftData.

## Local models

- `NoteEntry`: title, body, createdAt, updatedAt.
- `HealthEntry`: date, waterGlasses, movementMinutes, mood.
- `ExpenseEntry`: title, amount, category, date.

All three models are stored on the device. There is no cloud sync in this MVP.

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
- The iPad app stores the key in Keychain.
- AI errors return generic messages and do not expose internals.
- Private notes, health and finance data are never sent to the Worker.

## Visual system

The MVP uses a near-black background, neon green accents, translucent cards, gradients and shadows. These create a 3D illusion without requiring RealityKit. Real 3D scenes can be added later as a separate module.
