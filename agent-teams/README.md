# Agent Teams — Reference Copies

> **The authoritative source of truth is `.claude/agents/`** — that is where Claude Code
> reads and loads agent definitions at runtime. Edit files there first.
>
> Files in this directory are kept as human-readable reference copies for documentation,
> architecture review, and client presentations.

## Agent Roster

| Agent | Layer | Scope | Model |
|-------|-------|-------|-------|
| `data-engineer-agent` | 02 — Data & Ingestion | POC | Sonnet |
| `rag-engineer-agent` | 03 — Knowledge & Retrieval | POC | Sonnet |
| `orchestration-engineer-agent` | 04 — Agent Orchestration | POC | Sonnet |
| `tool-engineer-agent` | 05 — Tool & Plugin | POC | Sonnet |
| `integration-engineer-agent` | 04 — Enterprise Integration | POC | Sonnet |
| `infrastructure-engineer-agent` | 05 — Infrastructure | POC | Sonnet |
| `safety-engineer-agent` | 07 — Safety & Evaluation | POC | Sonnet |
| `ux-engineer-agent` | 06 — UX & Interface | POC | Sonnet |
| `test-engineer-agent` | 08 — Testing (cross-cutting) | POC | Sonnet |
| `demo/demo-ai-agent` | AI Logic | DEMO | Haiku |
| `demo/demo-api-agent` | API | DEMO | Haiku |
| `demo/demo-ui-agent` | UI | DEMO | Haiku |

## How Agent Teams Works (vs Sub-agents)

Claude Code has two distinct multi-agent features:

**Sub-agents** (`.claude/agents/` files with YAML frontmatter):
- Spawned by the lead agent to do focused tasks
- Report results back to the lead only
- The `.md` files here define their name, description, tools, and model

**Agent Teams** (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`):
- Full Claude Code sessions coordinating as a team
- Teammates can message each other directly (not just the lead)
- Shared task list with dependency tracking and self-claiming
- Config lives at `~/.claude/teams/{team-name}/` at runtime
- The `.claude/agents/` files are loaded as context when a teammate is spawned

This framework uses **both**: the lead agent spawns teammates (Agent Teams) and
those teammates are configured via the `.claude/agents/` definition files.

## `team-manifest-template.md`
Copy and complete for each new client project to document which agents are active,
what data sources are used, and the quality gate sign-off checklist.
