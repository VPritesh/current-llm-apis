# Changelog

## [1.0.0] - 2026-12
### Added
- Initial release of `current-llm-apis` skill using the open `SKILL.md` standard.
- Provider references for Anthropic (`2026-10-21`), OpenAI, Google Gemini, Ollama local, and multi-provider fallback routing.
- `scripts/check-env.sh` helper to check API key presence without exposing secrets. Takes provider names and exits `1` when one is missing.

### Changed before publishing
- Default models: OpenAI `gpt-6-luna`, Gemini `gemini-3.8-flash`.
- Samples check for refusals and truncated output; Gemini samples set timeouts and retries.
- Fallback routing stops on non-transient errors, retries timeouts, and can restrict sensitive data to local providers.
