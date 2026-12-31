# Daying
my day—my way

Daying is now an installable web app (PWA) for iPad. It runs in Safari without Xcode or a Mac.

## Open on iPad

1. Publish the `web/` folder to an HTTPS static host.
2. Open the published URL in Safari.
3. Tap **Share → Add to Home Screen** to install Daying like an app.

For Cloudflare Pages, connect this repository, leave the build command empty, and set the build output directory to `web`.

## Features

- **Day:** notes count, latest movement, and this month's expenses.
- **Notes:** create, edit, and delete local notes.
- **Health:** water, movement, and mood check-ins.
- **Finance:** expenses in UAH with a monthly total.
- **AI Studio:** generate SwiftUI widget code through Cloudflare Workers AI.
- Dark neon styling with gradients, shadows, and a 3D illusion.
- Service worker caching for the app shell and an installable web manifest.

## Local checks

```bash
npm test
npm run check
cd cloudflare-worker
npm test
node --check src/index.js
```

The service worker and installable PWA require HTTPS. localhost is also supported by browsers for development.

## Cloudflare AI

The protected endpoint is in `cloudflare-worker/`.

```bash
cd cloudflare-worker
npx wrangler@latest login
npx wrangler@latest secret put DAYING_API_KEY
npx wrangler@latest deploy
```

In **AI Studio**, enter the Worker's HTTPS base URL and the same API key. The Worker URL is saved in `localStorage`; the API key is kept only in page memory and is not saved after reload.

For a public multi-user deployment, protect the Worker with Cloudflare Access instead of relying on a browser-held API key.

## Scriptable

An optional Scriptable launcher is in `scriptable-widget/`. Set its `openURL` value to the published web app URL. See [scriptable-widget/README.md](scriptable-widget/README.md).

## Privacy

- Notes, health check-ins, and expenses are stored in browser `localStorage` on the iPad.
- Clearing browser data removes them; there is no cloud sync in this MVP.
- Only the AI prompt is sent to the Worker. Private app data is not sent.
- No real API keys or secrets are committed.

## Structure

- `web/` — PWA HTML, CSS, JavaScript, manifest, service worker, and icons.
- `cloudflare-worker/` — protected AI endpoint and tests.
- `scriptable-widget/` — optional iPad launcher.
- `tests/` — web logic tests.
- `docs/ARCHITECTURE.md` — data flow and security decisions.
