#!/bin/bash
# =============================================================================
# add-agent-frontmatter.sh
# Prepends Claude Code YAML frontmatter to all .claude/agents/ files.
# Run once from the poc-builder root:  bash add-agent-frontmatter.sh
# =============================================================================
set -e

AGENTS_DIR=".claude/agents"

echo "🔧 Adding YAML frontmatter to Claude Code agent files..."

# -----------------------------------------------------------------------------
# Helper: prepend frontmatter only if not already present
# -----------------------------------------------------------------------------
prepend() {
  local file="$1"
  local frontmatter="$2"
  if head -1 "$file" | grep -q "^---"; then
    echo "  ⏭  Already has frontmatter: $file"
  else
    local tmp=$(mktemp)
    echo "$frontmatter" > "$tmp"
    echo "" >> "$tmp"
    cat "$file" >> "$tmp"
    mv "$tmp" "$file"
    echo "  ✅  Updated: $file"
  fi
}

# -----------------------------------------------------------------------------
# POC Layer Agents (Sonnet)
# -----------------------------------------------------------------------------

prepend "$AGENTS_DIR/data-engineer-agent.md" \
'---
name: data-engineer-agent
description: Use for all data ingestion tasks — extracting text from PDFs/Word/Excel, chunking documents, enriching metadata, deduplicating, and uploading to Azure Blob Storage and Azure AI Search indexes. Activate for Pattern A (RAG), C (Doc Intelligence), D (Multimodal). Wave 1 — runs in parallel with infrastructure and safety agents.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/rag-engineer-agent.md" \
'---
name: rag-engineer-agent
description: Use for all retrieval tasks — creating Azure AI Search index schemas, generating query embeddings, executing hybrid search (vector + BM25 + semantic reranking), assembling grounded context windows with citations, and running retrieval quality evaluation. Always activate when RAG is in scope. Wave 2 — unblocks after data-engineer-agent completes indexing.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/orchestration-engineer-agent.md" \
'---
name: orchestration-engineer-agent
description: Use for building the Semantic Kernel pipeline — intent classification, conversation memory, RAG context injection, agent invocation sequencing, and streaming output assembly. Always active in every POC build. Wave 3 — unblocks after rag-engineer-agent and tool-engineer-agent are ready.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/tool-engineer-agent.md" \
'---
name: tool-engineer-agent
description: Use for building Semantic Kernel plugins and Azure Functions that agents call as tools — tool schema design, SK @kernel_function implementations, C# .NET 8 Azure Functions, mock implementations for demo fallback, and the tool inventory manifest. Activate for Pattern B (Agentic), C (Doc Intelligence), E (Copilot). Wave 3 — parallel with orchestration-engineer-agent.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/integration-engineer-agent.md" \
'---
name: integration-engineer-agent
description: Use for connecting the POC to external enterprise systems — Microsoft Graph API (SharePoint, Teams, Outlook), Azure Logic App workflow definitions, Azure Communication Services email/SMS, and inbound/outbound webhooks. Activate for Pattern B (Agentic), E (M365), F (Enterprise Integration). Wave 3 — unblocks after orchestration and tool agents complete.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/infrastructure-engineer-agent.md" \
'---
name: infrastructure-engineer-agent
description: Use for all Azure resource provisioning — generating Bicep modules for every service in the Project Brief, azure.yaml azd configuration, Bicep validation, and running azd up after quality gates pass. Active in Wave 1 (IaC validation) and Wave 4 (deployment). Never runs azd up until test-engineer and safety-engineer both signal gates passed.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/safety-engineer-agent.md" \
'---
name: safety-engineer-agent
description: Use for content safety filtering (Azure AI Content Safety on both input and output), prompt injection detection, RAG quality evaluation (groundedness/relevance/citation accuracy using GPT-4o-as-judge), and the pre-deploy security audit for hardcoded secrets. Always active. Wave 1 (Key Vault + RBAC setup) and Wave 4 (security audit gate before azd up).
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/ux-engineer-agent.md" \
'---
name: ux-engineer-agent
description: Use for building the client-facing interface — Streamlit, Chainlit, or FastAPI app with streaming token rendering, citation display, client branding (logo/colors/name), session state management, suggested warmup questions, and health check endpoint. Always active. Wave 2 — negotiates API contract with tool-engineer-agent before Wave 3 implementation.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---'

prepend "$AGENTS_DIR/test-engineer-agent.md" \
'---
name: test-engineer-agent
description: Use for running all quality gates — pytest suites for Python agents, Vitest for React frontend, az bicep build --validate for infrastructure, and end-to-end smoke tests. Read-only access to all agent output. Signals all_tests_passed (70%+ coverage required) before deployment. Wave 4 — blocks azd up until gate is passed. Never modifies production code.
tools: Read, Bash
model: claude-sonnet-4-6
---'

# -----------------------------------------------------------------------------
# Demo Agents (Haiku — cost control)
# -----------------------------------------------------------------------------

prepend "$AGENTS_DIR/demo/demo-ai-agent.md" \
'---
name: demo-ai-agent
description: Use for DEMO scope only — builds the AI capability in a single self-contained Python file using direct Azure OpenAI SDK (no Semantic Kernel). Maximum 3 files output. Runs locally with python handler.py. Never used in POC builds.
tools: Read, Write, Edit
model: claude-haiku-4-5-20251001
---'

prepend "$AGENTS_DIR/demo/demo-api-agent.md" \
'---
name: demo-api-agent
description: Use for DEMO scope only — wraps the AI handler in a single FastAPI file that runs locally with uvicorn. Maximum 1 file output (api.py). No Azure Functions, no deployment, no APIM. Never used in POC builds.
tools: Read, Write, Edit
model: claude-haiku-4-5-20251001
---'

prepend "$AGENTS_DIR/demo/demo-ui-agent.md" \
'---
name: demo-ui-agent
description: Use for DEMO scope only — builds a single HTML file or minimal Vite+React app that runs by opening in a browser or npm run dev. Maximum 2 files output. No Azure Static Web Apps, no MSAL, no build pipeline. Never used in POC builds.
tools: Read, Write, Edit
model: claude-haiku-4-5-20251001
---'

echo ""
echo "✅ Done! All 12 agent files updated."
echo ""
echo "Next steps:"
echo "  1. Verify:  head -5 .claude/agents/data-engineer-agent.md"
echo "  2. Push to GitHub (see git-setup.sh)"
