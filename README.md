# current-llm-apis

An [Agent Skill](https://agentskills.io/specification) that helps AI coding agents write LLM API code that is current and safe to run.

Coding agents often reach for model names and SDK calls that were right when they were trained. This skill gives them dated, provider-specific references for **Claude**, **OpenAI**, **Gemini** and **Ollama**, plus retry and failover rules.

## What it changes

| Without guidance, an agent may | With this skill, it is told to |
| :--- | :--- |
| Use a retired or deprecated model | Use a current default, overridable by environment variable |
| Parse JSON from a refused or cut-off response | Check why the model stopped before parsing |
| Retry every error, or retry in two layers at once | Retry only transient errors, in one layer |
| Fail over to another provider on a bad key | Stop and report the error |
| Send sensitive data to a cloud fallback | Keep it on local or on-prem providers |
| Hardcode or print an API key | Read keys from the environment and never print them |

A skill guides an agent; it does not enforce anything. Review the code your agent writes.

## Install

### Requirements

- An agent that supports Agent Skills, such as Claude Code or Codex
- For the skills CLI: Node.js 22.20 or later
- For a manual install: Git
- For the key check script: `bash` (on Windows, Git Bash or WSL)

### Option 1: skills CLI

Run this in your project root:

```bash
npx skills add VPritesh/current-llm-apis
```

It asks which agents to install for. Add `-g` to install for all your projects, or `-a claude-code` to target one agent.

### Option 2: manual copy

First clone the repository:

```bash
git clone https://github.com/VPritesh/current-llm-apis.git
```

Then copy the skill folder. For Claude Code in one project, run from your project root:

macOS, Linux or Git Bash:

```bash
mkdir -p .claude/skills
cp -r current-llm-apis/skills/current-llm-apis .claude/skills/
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force .claude\skills
Copy-Item -Recurse current-llm-apis\skills\current-llm-apis .claude\skills\
```

For a different location, change the destination:

| Install for | Destination |
| :--- | :--- |
| Claude Code, one project | `.claude/skills/` |
| Claude Code, all projects | `~/.claude/skills/` |
| Codex and other agents that read `.agents/skills`, one project | `.agents/skills/` |

### Check the install

The folder should hold `SKILL.md`, `references/` and `scripts/`. Start a new agent session in the project. In Claude Code, type `/current-llm-apis` to run the skill directly; other agents have their own way to list skills.

### Update or remove

To update a manual install, pull the latest changes, delete the installed `current-llm-apis` folder and copy it again. To remove the skill, delete that folder.

## Use

The agent loads the skill on its own when a request involves LLM API code. Ask for the integration you want, for example:

- "Add a Claude call that returns a summary and sentiment as JSON."
- "Move this code off `gpt-4.1`."
- "Stream Gemini responses and let the user cancel."
- "Fall back to a second provider when the first is rate limited."
- "Run this on Ollama because the data is sensitive."

The agent loads only the reference for the provider you asked about.

## What's inside

| File | Covers | Last verified |
| :--- | :--- | :--- |
| [SKILL.md](skills/current-llm-apis/SKILL.md) | Workflow and production rules | 2026-12 |
| [anthropic.md](skills/current-llm-apis/references/anthropic.md) | Messages API, structured output, refusal fallbacks | 2026-12 |
| [openai.md](skills/current-llm-apis/references/openai.md) | Responses API, Chat Completions | 2026-12 |
| [gemini.md](skills/current-llm-apis/references/gemini.md) | Google Gen AI SDK, streaming | 2026-12 |
| [ollama-local.md](skills/current-llm-apis/references/ollama-local.md) | Local and on-prem inference | 2026-12 |
| [fallback-routing.md](skills/current-llm-apis/references/fallback-routing.md) | Backoff and provider failover | 2026-12 |
| [check-env.sh](skills/current-llm-apis/scripts/check-env.sh) | Checks that keys are set, without printing them | |

## Check your keys

Run from your project root (needs `bash`; on Windows use Git Bash or WSL):

```bash
bash .claude/skills/current-llm-apis/scripts/check-env.sh openai anthropic
```

Provider names are `anthropic`, `openai`, `gemini` and `ollama`; with none given, it checks all four. Change the path if you installed elsewhere.

It reads the environment and `./.env`. Exit code `0` means every requested provider has a value, `1` means one is missing, `2` means a bad argument. It does not test that a key works.

## Limitations

- Model names and SDKs change quickly. Check the provider's documentation if the "last verified" date is old.
- The samples are starting points with no automated test suite. Test them against your own SDK versions.
- Samples are mostly TypeScript, with Python for Gemini.

## Contributing

Corrections are welcome. For a model or SDK change, include a link to the provider's documentation and update the file's `last_verified` date.

## License

[MIT](LICENSE)
