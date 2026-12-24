---
last_verified: 2026-12
api_version: 2026-10-21
---

# Anthropic Claude API Integration

## Current SDKs
- **TypeScript:** `@anthropic-ai/sdk` (`>= 1.0.0`)
- **Python:** `anthropic` (`>= 2.0.0`)
- **C# (.NET):** `Anthropic` (`>= 13.0.0`)
- **Go:** `github.com/anthropics/anthropic-sdk-go/v2`
- **Env Var:** `ANTHROPIC_API_KEY`

## Banned / Breaking Patterns (`2026-10-21`)
- **DO NOT** send `temperature`, `top_p`, or `top_k` on API version `2026-10-21` — sending any of them returns HTTP `400`, even at default values.
- **DO NOT** use the deprecated `output_format` parameter — use `output_config.format` with `type: "json_schema"`.
- **DO NOT** place document blocks directly in `assistant` messages (returns `400`); send documents in `user` messages.
- **DO NOT** pass both `api_key` and `auth_token` to the client constructor (raises `ValueError` in Python v2).
- **Proxy/Gateway Warning:** New SDK majors send `Authorization: Bearer` instead of `X-Api-Key`.
- **License Note:** New SDK majors are Apache 2.0 (older majors were MIT).

## TypeScript Pattern (Structured Output)
Server-side `fallbacks` is not available on Amazon Bedrock, Vertex AI or Microsoft Foundry. Remove `betas` and `fallbacks` there and use the SDK's refusal-fallback middleware.

```typescript
import Anthropic from "@anthropic-ai/sdk";

const client = new Anthropic({
  apiKey: process.env.ANTHROPIC_API_KEY,
  timeout: 30_000,
  maxRetries: 2,
});

export async function extractSummary(text: string) {
  const response = await client.beta.messages.create({
    model: process.env.ANTHROPIC_MODEL ?? "claude-opus-5-6",
    max_tokens: 16000,
    // On a policy refusal, the API retries on a fallback model in the same call.
    betas: ["server-side-fallback-2026-07-01"],
    fallbacks: "default",
    messages: [{ role: "user", content: text }],
    output_config: {
      effort: "medium",
      format: {
        type: "json_schema",
        schema: {
          type: "object",
          properties: {
            summary: { type: "string" },
            sentiment: { type: "string", enum: ["positive", "neutral", "negative"] },
          },
          required: ["summary", "sentiment"],
          additionalProperties: false,
        },
      },
    },
  });

  // Accept only a finished answer: rejects "refusal", "max_tokens",
  // "schema_enforcement_failed" and anything added later.
  if (response.stop_reason !== "end_turn") {
    throw new Error(`Anthropic stopped with ${response.stop_reason}; output not usable.`);
  }

  const block = response.content.filter((b) => b.type === "text").at(-1);
  if (!block) throw new Error("Anthropic returned no text block.");
  return JSON.parse(block.text);
}
```
