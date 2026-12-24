---
last_verified: 2026-12
---

# Multi-Provider Fallback & Retry Patterns

## Rules
1. **Retry transient errors only:** timeouts, connection errors, `408`, `429` and `5xx` (including `529` Overloaded).
2. **Stop on everything else:** `400`, `401`, `403`, `404`, refusals and parse errors are thrown at once. Moving to another provider would hide a bad request or key.
3. **Retry in one layer:** with this wrapper, turn SDK retries off (`maxRetries: 0` for Anthropic and OpenAI, `retryOptions: { attempts: 1 }` for Gemini). Otherwise the counts multiply.
4. **Use exponential backoff with jitter:** Prevent thundering herds when multiple workers hit a rate limit simultaneously.
5. **Fail over across providers:** on persistent transient errors, move to the next provider using the common JSON schema subset.
6. **Sensitive data never leaves:** pass `sensitive: true` so only providers marked `local` are tried.

## TypeScript Pattern (Exponential Backoff + Provider Failover)
```typescript
type Provider<T> = { name: string; fn: () => Promise<T>; local?: boolean };

function isTransient(err: any): boolean {
  const status = err?.status ?? err?.response?.status;
  if (typeof status === "number") {
    return status === 408 || status === 429 || (status >= 500 && status <= 599);
  }
  // No HTTP status: retry only network failures and timeouts.
  const kind = `${err?.constructor?.name} ${err?.name}`;
  return /Connection|Timeout|AbortError/.test(kind) || err?.message === "fetch failed";
}

export async function withRetryAndFallback<T>(
  providers: Array<Provider<T>>,
  { retriesPerProvider = 2, sensitive = false, signal = undefined as AbortSignal | undefined } = {},
): Promise<{ provider: string; data: T }> {
  const allowed = sensitive ? providers.filter((p) => p.local) : providers;
  if (allowed.length === 0) throw new Error("No eligible LLM provider.");
  let lastError: unknown;

  for (const p of allowed) {
    for (let attempt = 0; attempt <= retriesPerProvider; attempt++) {
      signal?.throwIfAborted();
      try {
        return { provider: p.name, data: await p.fn() };
      } catch (err) {
        if (signal?.aborted || !isTransient(err)) throw err;
        lastError = err;
        if (attempt === retriesPerProvider) break;

        const baseMs = 500 * 2 ** attempt;
        const jitterMs = Math.floor(Math.random() * 250);
        await new Promise((r) => setTimeout(r, baseMs + jitterMs));
      }
    }
  }

  throw new Error(`All LLM providers failed. Last error: ${String(lastError)}`, { cause: lastError });
}
```
