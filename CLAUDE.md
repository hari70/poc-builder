# POC Builder — Execution Workspace

## What This Is
This is the **execution workspace** for the 3Cloud AI Engineering PoC Factory.
Code is generated and deployed from here. All framework knowledge, skills, agent
definitions, and client context live in the **Obsidian vault**.

## Knowledge Base (Obsidian Vault)
All framework logic is in the Obsidian vault — **not** in this repo.
MCP server `obsidian-vault` provides access at runtime.

**Vault root:** Set by `$VAULT_ROOT` environment variable.
- Work Mac: `$HOME/Library/CloudStorage/OneDrive-3Cloud/3Cloud`
- Personal Mac: `$HOME/Library/CloudStorage/OneDrive-Personal/PersonalVault`

### On Every Startup — Read These First
1. `Hari_Work/3Cloud-Practice/AI-Engineering/ENGINEERING.md` — tech standards + factory model
2. `Hari_Work/3Cloud-Practice/AI-Engineering/Agent-Factory/` — all factory pipeline files
3. `Hari_Work/_System/skills/poc-builder.md` — the `/poc-builder` skill definition
4. The client folder in `Hari_Work/Clients/{ClientName}/` if one exists
5. **Do not write a single file until you have read ENGINEERING.md.**

### Key Obsidian Paths
| Path | Purpose |
|------|---------|
| `Hari_Work/3Cloud-Practice/AI-Engineering/ENGINEERING.md` | Master context: tech standards, MAF patterns, build-time agents |
| `AI-Engineering/Agent-Factory/Master-Prompt.md` | PRD → architecture reasoning prompt |
| `AI-Engineering/Agent-Factory/PRD-Intake-Pipeline.md` | Tiered question generation from PRD |
| `AI-Engineering/Agent-Factory/Architecture-Selector.md` | Azure service + pattern selection |
| `AI-Engineering/Agent-Factory/Scope-Gate.md` | Demo vs POC classification |
| `AI-Engineering/Agent-Factory/Wave-Planner.md` | Wave-ordered task decomposition |
| `AI-Engineering/Agent-Factory/Agent-Roster.md` | 5-agent team composition + file scopes |
| `AI-Engineering/Templates/` | Demo-Template, POC-Template, AGENTS-MD-Template |
| `AI-Engineering/Quality-Gates/` | Test + security gates |
| `Hari_Work/Clients/` | Client context, deliverables, SOWs |
| `Hari_Work/_System/skills/poc-builder.md` | Full `/poc-builder` skill definition |

## This Repo — Execution Only

### Directory Structure
```
poc-builder/
├── CLAUDE.md          ← you are here
├── .claude/
│   ├── settings.json  ← MCP servers, agent teams config, hooks
│   └── agents/        ← Claude Code agent definitions (5-agent model)
├── input/             ← client PRDs and data (gitignored)
└── output/            ← generated project code (gitignored)
```

### How Projects Are Built
1. Client PRD lands in `input/{client-name}/`
2. Run `/poc-builder {ClientName}` — reads Obsidian context, classifies scope
3. Output scaffolded under `output/{client-name}-{scope}/` or `~/AI-Projects/{client-name}-{scope}/`
4. Each project gets its own CLAUDE.md, AGENTS.md, and README.md

### Completed Projects (separate repos)
- `~/AI-Projects/keybank-demo/` — KeyBank KeyPro RAG Demo (Next.js 15 + shadcn)
- `output/drhorton-demo/` — D.R. Horton Vendor Intelligence Demo (Python + FastAPI)
- `output/yeti-warranty-demo/` — YETI Warranty Vision Demo
- `output/yeti-warranty-poc/` — YETI Warranty POC (full Azure stack)

## Hard Rules
| Rule | Why |
|------|-----|
| Never commit `.env` or files in `input/` | Secrets and client data |
| Show cost estimate before spawning agents | Token cost control |
| Show plan and wait for approval | User stays in control |
| Framework logic lives in Obsidian, not here | Single source of truth |
| Bicep only for IaC | 3Cloud standard |
| No hardcoded credentials | Security audit gate |
