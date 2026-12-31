const json = (body, status = 200, headers = {}) => new Response(JSON.stringify(body), {
  status,
  headers: {
    "content-type": "application/json; charset=utf-8",
    ...headers
  }
});

const corsHeaders = (env, request) => ({
  "access-control-allow-origin": env.ALLOWED_ORIGIN || request.headers.get("origin") || "*",
  "access-control-allow-headers": "Authorization, Content-Type",
  "access-control-allow-methods": "POST, OPTIONS",
  "access-control-max-age": "86400",
  "vary": "Origin"
});

const isAuthorized = (request, env) => {
  if (!env.DAYING_API_KEY) {
    return false;
  }
  return request.headers.get("authorization") === `Bearer ${env.DAYING_API_KEY}`;
};

const readPrompt = async (request) => {
  let body;
  try {
    body = await request.json();
  } catch {
    return { error: "Invalid JSON body" };
  }
  if (!body || typeof body !== "object" || typeof body.prompt !== "string" || !body.prompt.trim()) {
    return { error: "prompt is required" };
  }
  const prompt = body.prompt.trim();
  if (prompt.length > 4000) {
    return { error: "prompt is too long" };
  }
  return { prompt };
};

const extractCode = (value) => {
  if (typeof value !== "string") {
    return "";
  }
  return value
    .replace(/^```(?:swift|swiftui)?\s*/i, "")
    .replace(/\s*```$/, "")
    .trim();
};

const generateWidget = async (request, env, headers) => {
  if (!env.DAYING_API_KEY) {
    return json({ error: "Server is not configured" }, 503, headers);
  }
  if (!isAuthorized(request, env)) {
    return json({ error: "Unauthorized" }, 401, headers);
  }
  const parsed = await readPrompt(request);
  if (parsed.error) {
    return json({ error: parsed.error }, 400, headers);
  }
  if (!env.AI || typeof env.AI.run !== "function") {
    return json({ error: "AI binding is not configured" }, 503, headers);
  }
  try {
    const model = env.AI_MODEL || "@cf/meta/llama-3-8b-instruct-fp16";
    const result = await env.AI.run(model, {
      messages: [
        {
          role: "system",
          content: "You generate SwiftUI WidgetKit code for iOS 17. Return only raw Swift code without markdown. Use a dark background and a neon green accent."
        },
        {
          role: "user",
          content: parsed.prompt
        }
      ],
      max_tokens: 1500,
      temperature: 0.2
    });
    const code = extractCode(result?.response ?? result?.result);
    if (!code) {
      return json({ error: "The model returned an empty response" }, 502, headers);
    }
    return json({ code, model }, 200, headers);
  } catch {
    return json({ error: "AI generation failed" }, 502, headers);
  }
};

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const headers = corsHeaders(env, request);
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers });
    }
    if (url.pathname === "/health" && request.method === "GET") {
      return json({ ok: true }, 200, headers);
    }
    if (url.pathname === "/api/ai/generate-widget" && request.method === "POST") {
      return generateWidget(request, env, headers);
    }
    return json({ error: "Not found" }, 404, headers);
  }
};
