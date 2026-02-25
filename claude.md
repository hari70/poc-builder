# POC Builder Framework — 3Cloud AI Practice

## Purpose
Reusable factory for building Azure AI demos and POCs from client Project Briefs
using the Microsoft technology stack and Claude Agent Teams.

---

## On Every Startup — Read These First
1. `/skills/` — all skill files before any task
2. `/meta-prompt/master-prompt.md` — the core reasoning prompt
3. The Project Brief in `/input/` — most recently modified file
4. **Do not write a single file until you have read all three.**

---

## Starting a New Client Project

1. Client Project Brief will be in `/input/`
2. Read it fully — both Part A (business) and Part B (framework spec)
3. **Show the cost estimate** (see Scope Gate below) and wait for approval
4. Enter plan mode — build wave-ordered task list, wait for approval
5. Scaffold output under `/output/[client-name]-[date]/`
6. Generate starter code per agent with its own README.md

---

## Scope Gate — Determines Everything

Read Section B1 of the Project Brief. Apply this rule with no exceptions:

\`\`\`
SCOPE = DEMO  →  3 demo agents (demo-ai, demo-api, demo-ui)
                 Model: Haiku for all (cost control)
                 Output: /output/{project}-demo/ (local run only, no azd)
                 Target: working demo in 20–40 minutes

SCOPE = POC   →  8 engineer agents (7 layers + test-engineer)
                 Model: Sonnet for layer agents, Haiku for test + safety audit
                 Output: /output/{project}-poc/ (deploys to Azure via azd up)
                 Target: deployed POC in 2–4 hours
\`\`\`

**If scope is ambiguous, ask before proceeding. Never assume.**

---

## Cost Estimate — Show Before Spawning Any Agent

### DEMO estimate (show this, wait for yes/no):
\`\`\`
DEMO COST ESTIMATE: {project-name}
────────────────────────────────────────────
Agents:    3  (demo-ai-agent, demo-api-agent, demo-ui-agent)
Model:     Haiku (all 3) — ~10x cheaper than Opus
Files:     3 per agent max = 9 files total
Est. tokens: ~36K
Est. time:   20–40 minutes
Output:    /output/{project}-demo/ — local run, no Azure deploy
────────────────────────────────────────────
Proceed? (yes/no)
\`\`\`

### POC estimate (show this, wait for yes/no):
\`\`\`
POC COST ESTIMATE: {project-name}
────────────────────────────────────────────
Agents:    8  (7 layer engineers + test-engineer)
Model:     Sonnet for layer agents, Haiku for test + safety audit
Est. tokens: ~185K (Sonnet/Haiku mix)
Est. time:   2–4 hours
Output:    /output/{project}-poc/ — deploys to Azure via azd up

This is ~5x the cost of a DEMO build.
Confirm POC scope is correct? (yes/no)
\`\`\`

---

## Plan Mode — Required for All Scope Levels

After cost estimate is approved, enter plan mode. Build a wave-ordered dependency
plan and wait for explicit approval before spawning any agent.

### POC Wave Structure:
\`\`\`
PLAN: {project-name} — POC
────────────────────────────────────────────────────
Wave 1 — Parallel (no dependencies):
  • data-engineer-agent            → storage schemas, AI Search indexes
  • infrastructure-engineer-agent  → Bicep for all B3 services
  • safety-engineer-agent          → Key Vault structure, RBAC definitions

Wave 2 — Unblocks when Wave 1 complete:
  • rag-engineer-agent             → RAG pipeline (needs: data indexes ready)
  • ux-engineer-agent              → negotiate API contract with tool-engineer

Wave 3 — Unblocks when Wave 2 complete:
  • tool-engineer-agent            → Azure Functions (needs: RAG outputs defined)
  • orchestration-engineer-agent   → SK orchestration (needs: tools defined)
  • integration-engineer-agent     → webhooks, Logic Apps

Wave 4 — Final gates + deployment:
  • test-engineer-agent            → full test suite, Bicep validation
  • safety-engineer-agent          → audit all output for secrets
  • infrastructure-engineer-agent  → azd up (only after both gates pass)
────────────────────────────────────────────────────
Awaiting your approval.
\`\`\`

### DEMO Wave Structure:
\`\`\`
PLAN: {project-name} — DEMO
────────────────────────────────────────────────────
Step 1: demo-ai-agent    → demo/ai/handler.py (AI logic, Haiku)
Step 2: demo-api-agent   → demo/api/api.py (FastAPI wrapper, Haiku)
Step 3: demo-ui-agent    → demo/ui/index.html (UI, Haiku)
────────────────────────────────────────────────────
Awaiting your approval.
\`\`\`

---

## Agent Routing

### POC Agents — .claude/agents/ (symlinked from agent-teams/)
| Agent | Layer | Wave |
|-------|-------|------|
| data-engineer-agent.md | 1 — Data | 1 |
| rag-engineer-agent.md | 2 — AI/ML (RAG) | 2 |
| orchestration-engineer-agent.md | 2 — AI/ML (Orchestration) | 3 |
| tool-engineer-agent.md | 3 — Application | 3 |
| integration-engineer-agent.md | 4 — Integration | 3 |
| infrastructure-engineer-agent.md | 5 — Infrastructure | 1 + 4 |
| safety-engineer-agent.md | 6 — Security | 1 + 4 |
| ux-engineer-agent.md | 7 — UX | 2 |
| test-engineer-agent.md | QA — Cross-cutting | 4 |

### DEMO Agents — .claude/agents/demo/
| Agent | Role |
|-------|------|
| demo-ai-agent.md | AI logic, 3 files max, Haiku |
| demo-api-agent.md | Local FastAPI, 1 file, Haiku |
| demo-ui-agent.md | HTML or minimal React, 2 files, Haiku |

---

## Quality Gates — POC Only

Two gates must pass before azd up is allowed:
1. test-engineer-agent signals all_tests_passed (70%+ coverage)
2. safety-engineer-agent signals security_audit_passed (0 hardcoded secrets)

---

## Azure OpenAI Configuration

- All agent code must use environment variables — never hardcode keys or endpoints
- Required vars for every project: AOAI_ENDPOINT, AOAI_API_KEY, AOAI_DEPLOYMENT
- Use Semantic Kernel SDK for all POC agent orchestration
- Use direct Azure OpenAI SDK for DEMO builds (no Semantic Kernel overhead)
- Default model: GPT-4o unless Project Brief Section B5 specifies otherwise

---

## Coding Standards

- Python 3.11 for orchestration, ingestion, and Azure Functions
- C# .NET 8 for Azure Functions when project specifies C#
- React 18 + TypeScript + Tailwind + Vite for all POC frontends
- Vanilla HTML/JS for DEMO frontends
- Bicep only for all Azure infrastructure — no ARM JSON, no Terraform
- Every agent gets its own folder + README.md
- Every project ships with .env.example listing all required variables

---

## Hard Rules — Cannot Be Overridden

| Rule | Why |
|------|-----|
| Always ask before touching /infrastructure/ | Deployment is irreversible |
| Never commit .env or files in /input/ | Secrets and client data protection |
| Prototypes must be built for extensibility into POC | No throwaway demos |
| Follow Azure Well-Architected Framework | 3Cloud delivery standard |
| No hardcoded credentials anywhere | Security audit will catch and block |
| Bicep only for IaC | Consistency across all 3Cloud projects |
| Show cost estimate before spawning agents | Token cost control |
| Show plan and wait for approval | You stay in control |
| Run azd up only after both quality gates pass | No broken deployments |
