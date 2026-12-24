---
name: current-llm-apis
description: Integrates Anthropic Claude, OpenAI (ChatGPT), Google Gemini, and local Ollama APIs using current SDKs, structured outputs, streaming, and production error handling. Trigger whenever adding, debugging, migrating, or refactoring LLM API calls, SDK clients, or multi-provider routing.
license: MIT
---

# Current LLM APIs

Follow these steps whenever integrating or updating an AI provider API:

1. **Load ONLY the Needed Reference:** Read only the file matching the requested provider from `references/`:
   - **Claude / Anthropic** -> `references/anthropic.md`
   - **ChatGPT / OpenAI** -> `references/openai.md`
   - **Gemini / Google AI** -> `references/gemini.md`
   - **Ollama / Local On-Prem** -> `references/ollama-local.md`
   - **Multi-provider / Failover / Retries** -> `references/fallback-routing.md`

2. **Check Environment Safely:** Stay in the project root (the script reads `.env` from the current directory) and run the script by its path inside this skill's directory, naming only the providers in use:

   ```bash
   bash <skill-dir>/scripts/check-env.sh openai anthropic
   ```

   `<skill-dir>` is the folder holding this `SKILL.md`. Exit code `1` means a requested provider is not configured. It checks that a value exists, not that the key works. On Windows, run it with Git Bash or WSL. Never print or log raw API key values.

3. **Enforce Production Standards:**
   - **No hardcoded keys:** Always read credentials from environment variables.
   - **Strict Structured Outputs:** Use native JSON Schema APIs rather than regex/prompt-only JSON parsing.
   - **Timeouts & Retries:** Set explicit request timeouts. Retry timeouts, connection errors, `429` and `5xx` with exponential backoff and jitter. Retry in one layer only: the SDK or your own wrapper, never both.
   - **Sensitive data stays local:** Never fail over from a local model to a cloud provider for PII or other sensitive data.
   - **Handle Non-Schema Failures:** Always check for refusals, `max_tokens` truncation, and semantic validation before consuming parsed JSON.
   - **Cross-Provider Schema Subset:** If building a shared interface across providers, keep root as an object, mark every property `required` (use nullable for optional), set `additionalProperties: false`, and avoid recursive schemas or numeric bounds inside the JSON schema.
