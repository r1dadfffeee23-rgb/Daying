# Daying Cloudflare Worker

## Endpoints

- `GET /health` — public health check.
- `POST /api/ai/generate-widget` — protected SwiftUI code generation.

Generation requires `Authorization: Bearer <DAYING_API_KEY>` and a JSON body with a non-empty `prompt` of at most 4000 characters.

The Daying PWA calls this endpoint from AI Studio. The browser keeps the API key only in page memory; it is not written to `localStorage`.

## Deploy

```bash
npm test
npx wrangler@latest login
npx wrangler@latest secret put DAYING_API_KEY
npx wrangler@latest deploy
```

Enable Workers AI in the Cloudflare account if it is not enabled yet. The AI binding and model are configured in `wrangler.toml`.

For a public multi-user deployment, protect the endpoint with Cloudflare Access. Do not commit `.dev.vars` or any real API key.
