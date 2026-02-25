#!/bin/bash
# =============================================================================
# git-setup.sh
# Initializes git, creates GitHub repo, pushes everything.
# Prerequisites: gh CLI installed and authenticated
#   brew install gh && gh auth login
# Run from poc-builder root:  bash git-setup.sh
# =============================================================================
set -e

REPO_NAME="poc-builder"
REPO_DESCRIPTION="3Cloud POC Builder Framework — Claude Code multi-agent system for accelerating Azure AI solution delivery"
REPO_VISIBILITY="private"   # Change to "public" if desired

echo "🔍 Checking prerequisites..."
command -v git >/dev/null 2>&1 || { echo "❌ git not found"; exit 1; }
command -v gh  >/dev/null 2>&1 || { echo "❌ gh CLI not found. Run: brew install gh && gh auth login"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "❌ gh not authenticated. Run: gh auth login"; exit 1; }
echo "  ✅ git and gh CLI ready"

# -----------------------------------------------------------------------------
# Step 1: Initialize git if needed
# -----------------------------------------------------------------------------
if [ ! -d ".git" ]; then
  echo ""
  echo "📁 Initializing git repository..."
  git init
  echo "  ✅ git init complete"
else
  echo ""
  echo "📁 Git repository already initialized"
fi

# -----------------------------------------------------------------------------
# Step 2: Ensure we're on main
# -----------------------------------------------------------------------------
CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "")
if [ -z "$CURRENT_BRANCH" ]; then
  echo "🌿 Creating main branch..."
  git checkout -b main
elif [ "$CURRENT_BRANCH" != "main" ]; then
  echo "🌿 Renaming branch to main..."
  git branch -m main
fi
echo "  ✅ On branch: main"

# -----------------------------------------------------------------------------
# Step 3: Stage and commit
# -----------------------------------------------------------------------------
echo ""
echo "📦 Staging all files (respecting .gitignore)..."
git add -A

echo ""
echo "📋 Files to be committed:"
git status --short

echo ""
echo "💬 Creating commit..."
git commit -m "feat: 3Cloud POC Builder Framework v2

Multi-agent Claude Code framework for accelerating Azure AI POC delivery.

Agent Teams (POC scope — 9 agents, Sonnet):
- data-engineer-agent: document extraction, chunking, AI Search indexing
- rag-engineer-agent: index schema, hybrid search, context assembly
- orchestration-engineer-agent: Semantic Kernel pipeline, streaming output
- tool-engineer-agent: SK plugins, Azure Functions (C# .NET 8), mock tools
- integration-engineer-agent: Microsoft Graph, Logic Apps, ACS webhooks
- infrastructure-engineer-agent: Bicep IaC, azd up, endpoint broadcast
- safety-engineer-agent: content safety, injection detection, RAG eval
- ux-engineer-agent: Streamlit/Chainlit/FastAPI, citation rendering
- test-engineer-agent: pytest/Vitest quality gate, blocks deployment

Subagents (DEMO scope — 3 agents, Haiku):
- demo-ai-agent, demo-api-agent, demo-ui-agent

Framework features:
- Scope gate: DEMO (3 Haiku agents, local) vs POC (9 Sonnet agents, Azure)
- Wave-ordered execution with dependency management
- Two quality gates before azd up (test + security)
- Build tracing via .claude/build-trace.jsonl
- Cost estimates shown before any agent spawn

Client projects: drhorton-demo, yeti-warranty-demo, yeti-warranty-poc, contoso-hr-poc" 2>/dev/null || echo "  ℹ️  Nothing new to commit (already committed)"

# -----------------------------------------------------------------------------
# Step 4: Create GitHub repo and push
# -----------------------------------------------------------------------------
echo ""
echo "🐙 Creating GitHub repository: $REPO_NAME..."

# Check if remote already exists
if git remote get-url origin >/dev/null 2>&1; then
  echo "  ℹ️  Remote 'origin' already exists:"
  git remote get-url origin
  echo "  Pushing to existing remote..."
  git push -u origin main
else
  # Create repo and push
  gh repo create "$REPO_NAME" \
    --description "$REPO_DESCRIPTION" \
    --$REPO_VISIBILITY \
    --source=. \
    --remote=origin \
    --push
  echo "  ✅ Repository created and pushed"
fi

# -----------------------------------------------------------------------------
# Done
# -----------------------------------------------------------------------------
echo ""
echo "🎉 Complete!"
echo ""
REPO_URL=$(gh repo view --json url -q .url 2>/dev/null || echo "check GitHub")
echo "  Repository: $REPO_URL"
echo ""
echo "  Verify agent frontmatter:"
echo "    head -6 .claude/agents/data-engineer-agent.md"
echo "    head -6 .claude/agents/demo/demo-ai-agent.md"
