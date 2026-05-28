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
| **All client demo deployments go to Azure — never Vercel, Netlify, Cloudflare Pages, etc.** | See below |

---

## Hosting Decision — Azure-only for client demos

**Adopted 2026-05-28** after the PruittHealth June-3 RFP build hit this directly.

### The decision

Every 3Cloud client demo / PoC deploys to **Azure**, in a **3Cloud-owned subscription**, under a **3Cloud-domain identity**. The default target is **Azure Container Apps + Azure Container Registry**; alternatives (App Service, Static Web Apps Gen 2, AKS) are picked per workload, but the cloud is always Azure. **Vercel, Netlify, Cloudflare Pages, Render, Railway, Fly.io, and similar non-Microsoft hosting platforms are not used for client artifacts.**

### Why

1. **The pitch matches the infrastructure.** 3Cloud is a Microsoft partner pitching Microsoft solutions to customers who already chose Microsoft. Any technical observer in the room — CIO opening DevTools, eval committee running `dig` on the URL — should see Azure, not AWS-hosted Vercel. The demo URL is part of the pitch.
2. **3Cloud ownership of the artifact.** Vercel projects under personal accounts get orphaned when engineers change roles or leave. Azure resources in a 3Cloud sub stay under 3Cloud governance regardless of who provisioned them.
3. **No GitHub-App-on-3Cloud-org dependency.** The 3CloudSolutions GitHub org locks down app installations to org owners. Vercel-style auto-deploy relies on a GitHub App webhook that engineers can't install themselves and admins routinely revoke. Container Registry + operator-local deploy script avoids this entire failure mode.
4. **Microsoft AD tenant restrictions are designed-around.** 3Cloud's main Azure AD tenant restricts application-registration permission to admins, blocking the Service-Principal pattern. The Azure Container Apps + ACR + operator-local pattern works with subscription Contributor alone — what engineers actually have.
5. **Cost discipline matches engagement size.** ACR Basic (~$5/mo) + Container Apps (scales to zero) is < $20 for the entire engagement.

### The pattern

The canonical reference is **`output/pruitt-demo/docs/deploy-azure.md`** — the PruittHealth demo's runbook. Copy it for any new client engagement. Two files transfer:

```
Dockerfile                          # multi-stage Next.js (or other framework) standalone build
infrastructure/azure/deploy.sh      # az acr build + az containerapp update
docs/deploy-azure.md                # the runbook
```

Steps the first engineer runs once per engagement:
1. `az login` + `az account set --subscription <3Cloud-sub-id>`
2. Provision the RG, Container Apps Environment, Container App (placeholder image), and ACR (with `--admin-enabled true`)
3. Register the ACR admin creds on the Container App via `az containerapp registry set`
4. From then on: `bash infrastructure/azure/deploy.sh` after every push

### What about CI/CD?

The standard pattern is **operator-local deploy**, not GitHub Actions, because:
- Service Principal creation requires Azure AD permission engineers don't have in the 3Cloud tenant
- The trade-off (one extra command per push) is acceptable for a 4-12-week engagement
- If 3Cloud IT later provisions a shared SP for an engagement, the workflow extension is documented in `deploy-azure.md`

### What about local dev?

Local development continues with `npm run dev` (or whatever the stack's standard is). The Azure deployment is the customer-facing artifact. Local dev never touches Azure.

### Scope

- **In scope:** client demos, PoCs, internal 3Cloud artifacts that will be shown to a customer
- **Out of scope:** personal projects, internal-only tooling that won't reach a customer, exploratory R&D notebooks. Engineers can use whatever hosting they want for those.
- **Production handoff:** when an engagement converts to a paid production build, the runbook documents the migration path from this demo pattern to the customer's own Azure subscription. The architecture stays Azure-native throughout — only the subscription changes.
