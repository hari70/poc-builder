# POC Builder Framework — 3Cloud AI Practice

## Purpose
Reusable factory for building Azure AI demos and POCs from 
client PRD documents using Microsoft technology stack.

## On Every Startup — Read These First
1. /skills/ — all skill files before any task
2. /meta-prompt/master-prompt.md — the core reasoning prompt

## Starting a New Client Project
1. Client PRD will be in /input/
2. Parse it → classify as demo or POC
3. Select template from /templates/demo/ or /templates/poc/
4. Scaffold output under /output/[client-name]-[date]/
5. Generate starter code per agent with its own README.md

## Azure OpenAI Configuration
- All agent code must use environment variables from .env
- Never hardcode keys or endpoints
- Use Semantic Kernel SDK for all agent orchestration
- Model: GPT-4o unless PRD specifies otherwise

## Coding Standards
- Python for orchestration and tooling scripts  
- C# .NET 8 for Azure Functions
- Bicep only for Azure infrastructure
- Every agent gets its own folder + README.md

## Hard Rules
- Always ask before touching /infrastructure/
- Never commit .env or files in /input/
- Prototypes must be built for extensibility into POC
- Follow Azure Well-Architected Framework
```

### Step 7 — Drop in Your Meta-Prompt

Save the prompt you shared earlier as:
```
/meta-prompt/master-prompt.md
