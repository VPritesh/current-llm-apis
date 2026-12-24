---
last_verified: 2026-12
---

# OpenAI API Integration

## Current SDKs
- **TypeScript:** `openai`
- **Python:** `openai`
- **Env Var:** `OPENAI_API_KEY`

## Deprecated Models
- **DO NOT** default to `gpt-4.1`, `gpt-4.1-mini`, `gpt-4o` or `gpt-4o-mini`: they shut down on January 14, 2027. OpenAI's listed replacement is `gpt-6-luna`. Check the [deprecations page](https://developers.openai.com/api/docs/deprecations).

## Request Shapes (Structured Outputs)
Prefer native Structured Outputs (`strict: true`) over legacy JSON mode (`type: "json_object"`), because JSON mode only guarantees valid syntax, not schema adherence.

- **Responses API:** `text: { format: { type: "json_schema", name, strict: true, schema } }`
- **Chat Completions API:** `response_format: { type: "json_schema", json_schema: { name, strict: true, schema } }`

## TypeScript Pattern (Responses API + Refusal and Truncation Checks)
```typescript
import OpenAI from "openai";

const client = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
  timeout: 30_000,
  maxRetries: 2,
});

export async function analyzeStructured(prompt: string) {
  const response = await client.responses.create({
    model: process.env.OPENAI_MODEL ?? "gpt-6-luna",
    input: prompt,
    text: {
      format: {
        type: "json_schema",
        name: "analysis_result",
        strict: true,
        schema: {
          type: "object",
          properties: {
            summary: { type: "string" },
            action_items: { type: "array", items: { type: "string" } },
          },
          required: ["summary", "action_items"],
          additionalProperties: false,
        },
      },
    },
  });

  // Truncated or filtered output is not safe to parse.
  if (response.status !== "completed") {
    const reason = response.incomplete_details?.reason ?? response.status;
    throw new Error(`OpenAI response not completed: ${reason}`);
  }

  const refused = response.output.some(
    (item) => item.type === "message" && item.content.some((c) => c.type === "refusal"),
  );
  if (refused) throw new Error("OpenAI refused the request.");
  if (!response.output_text.trim()) throw new Error("OpenAI returned empty output.");

  return JSON.parse(response.output_text);
}
```
