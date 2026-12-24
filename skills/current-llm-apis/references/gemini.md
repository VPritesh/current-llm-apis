---
last_verified: 2026-12
---

# Google Gemini API Integration

## Current SDKs
- **TypeScript / Node:** `@google/genai`
- **Python:** `google-genai` (`>= 3.12.0`)
- **Env Var:** `GEMINI_API_KEY`

## Banned / Deprecated Patterns
- **DO NOT** install or import `@google/generative-ai` or `google-generativeai` (legacy SDKs).
- **DO NOT** use superseded models such as `gemini-2.5-flash` or `gemini-3.7-flash`; the API now routes them to other models. Check current models via environment variable (`GEMINI_MODEL`) so deployments don't require code edits on deprecation.

## Python Pattern (Structured Output)
```python
import os
from pydantic import BaseModel
from google import genai
from google.genai import types

client = genai.Client(
    api_key=os.environ["GEMINI_API_KEY"],
    http_options=types.HttpOptions(
        timeout=30_000,  # milliseconds
        retry_options=types.HttpRetryOptions(attempts=3),  # includes the first call
    ),
)

class AnalysisResult(BaseModel):
    summary: str
    confidence: float

def generate_structured(prompt: str) -> AnalysisResult:
    response = client.models.generate_content(
        model=os.environ.get("GEMINI_MODEL", "gemini-3.8-flash"),
        contents=prompt,
        config=types.GenerateContentConfig(
            response_mime_type="application/json",
            response_schema=AnalysisResult,
        ),
    )
    # No candidates means the prompt was blocked. Anything but STOP is incomplete.
    if not response.candidates:
        raise RuntimeError(f"Gemini blocked the prompt: {response.prompt_feedback}")
    reason = response.candidates[0].finish_reason
    if reason != types.FinishReason.STOP:
        raise RuntimeError(f"Gemini stopped with {reason}; output not usable.")
    if not response.text:
        raise RuntimeError("Gemini returned an empty response.")
    return AnalysisResult.model_validate_json(response.text)
```

## TypeScript Pattern (Streaming with AbortController)
```typescript
import { GoogleGenAI } from "@google/genai";

const ai = new GoogleGenAI({
  apiKey: process.env.GEMINI_API_KEY,
  httpOptions: {
    timeout: 30_000, // milliseconds
    retryOptions: { attempts: 3 }, // includes the first call
  },
});

export async function* streamText(prompt: string, signal?: AbortSignal) {
  const response = await ai.models.generateContentStream({
    model: process.env.GEMINI_MODEL ?? "gemini-3.8-flash",
    contents: prompt,
    config: { abortSignal: signal },
  });

  let finishReason: string | undefined;
  for await (const chunk of response) {
    finishReason = chunk.candidates?.[0]?.finishReason ?? finishReason;
    if (chunk.text) yield chunk.text;
  }
  if (finishReason !== "STOP") {
    throw new Error(`Gemini stream ended with ${finishReason ?? "no finish reason"}.`);
  }
}
```
