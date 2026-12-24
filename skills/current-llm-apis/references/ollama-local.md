---
last_verified: 2026-12
---

# Ollama Local / On-Prem Integration

Use this pattern when handling sensitive consumer PII or running zero-cost local inference.

## Keeping Sensitive Data Local
Using the Ollama API does not by itself keep data on your machine:
- `OLLAMA_BASE_URL` can point to any server. Check the host before sending.
- Ollama cloud models (`-cloud` / `:cloud` names) run on Ollama's servers, even through `localhost`.
- Never fail over to a cloud provider for this data (see `fallback-routing.md`).

## Key Capabilities & Limits
- Ollama supports the OpenAI Chat Completions API at `http://localhost:11434/v1`.
- Ollama also supports the OpenAI **Responses API**, **non-stateful flavor only** (no `previous_response_id` or server-side conversation state).
- `apiKey` is required by the OpenAI SDK constructor but ignored by Ollama (pass `"ollama"` or read from env).

## TypeScript Pattern (Reusable OpenAI Client)
```typescript
import OpenAI from "openai";

const baseURL = process.env.OLLAMA_BASE_URL ?? "http://localhost:11434/v1";
const model = process.env.OLLAMA_MODEL ?? "llama3.1";

// Loopback, plus on-prem hosts you list yourself (comma-separated).
const trustedHosts = ["localhost", "127.0.0.1", "[::1]"].concat(
  process.env.OLLAMA_TRUSTED_HOSTS?.split(",") ?? [],
);

const localClient = new OpenAI({
  baseURL,
  apiKey: process.env.OLLAMA_API_KEY ?? "ollama",
  timeout: 60_000, // Local hardware can take longer on first cold-load
  maxRetries: 2,
});

export async function localComplete(prompt: string) {
  if (!trustedHosts.includes(new URL(baseURL).hostname) || /[-:]cloud$/.test(model)) {
    throw new Error("Refusing to send data: Ollama target is not local or on-prem.");
  }
  const completion = await localClient.chat.completions.create({
    model,
    messages: [{ role: "user", content: prompt }],
  });
  const choice = completion.choices[0];
  if (choice?.finish_reason !== "stop") {
    throw new Error(`Ollama stopped with ${choice?.finish_reason}; output not usable.`);
  }
  return choice.message.content ?? "";
}
```
