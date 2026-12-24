#!/usr/bin/env bash
# Usage: check-env.sh [anthropic|openai|gemini|ollama]... [--env-file PATH]
# Reports whether provider variables are configured. Never prints values.
# Exit: 0 all requested configured, 1 something missing, 2 bad usage.
set -euo pipefail

env_file=".env"
providers=()
while [ $# -gt 0 ]; do
  case "$1" in
    --env-file) [ $# -ge 2 ] || { echo "--env-file needs a path" >&2; exit 2; }
                env_file="$2"; shift 2 ;;
    anthropic|openai|gemini|ollama) providers+=("$1"); shift ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done
[ ${#providers[@]} -gt 0 ] || providers=(anthropic openai gemini ollama)

in_env_file() {
  # Non-empty assignment; allows "export ", rejects "", '' and comment-only values.
  [ -f "$env_file" ] &&
    tr -d '\r' < "$env_file" |
    grep -E "^[[:space:]]*(export[[:space:]]+)?$1=[[:space:]]*[^[:space:]#]" |
    grep -vqE "=[[:space:]]*(\"\"|'')[[:space:]]*(#.*)?$"
}

status=0
for p in "${providers[@]}"; do
  case "$p" in
    anthropic) names=(ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN) ;;
    openai)    names=(OPENAI_API_KEY) ;;
    gemini)    names=(GEMINI_API_KEY GOOGLE_API_KEY) ;;
    ollama)    names=(OLLAMA_BASE_URL) ;;
  esac
  found=""
  for v in "${names[@]}"; do
    if [ -n "${!v:-}" ]; then found="$v (environment)"; break; fi
    if in_env_file "$v"; then found="$v ($env_file)"; break; fi
  done
  if [ -n "$found" ]; then
    echo "OK: $p via $found"
  elif [ "$p" = ollama ]; then
    echo "DEFAULT: ollama uses http://localhost:11434/v1"
  else
    echo "MISSING: $p (${names[*]})"
    status=1
  fi
done
exit "$status"
