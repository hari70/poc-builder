# Skill: Foundation & Platform Layer
# AI Engineering Layer 1 of 7

## Purpose

The Foundation & Platform layer is the substrate everything else sits on. It establishes
the Azure OpenAI resource, sets model deployment configuration, manages API access patterns,
and enforces the credentials contract that all other layers consume.

In a demo or POC context, this layer is "done" when any agent can make a successful
inference call using only environment variables — no hardcoded values anywhere.

---

## Azure Services

| Service | Role | When to Use |
|---------|------|-------------|
| **Azure OpenAI Service** | LLM inference and embeddings | Always — the core intelligence layer |
| **Azure AI Foundry** | Model catalog, fine-tuning, evals hub | When client needs model comparison or custom fine-tune |
| **Azure Key Vault** | Secret management for production | POC and above — not required for demos |
| **Azure Managed Identity** | Keyless auth to Azure services | POC and above — prefer over API keys |
| **Azure API Management** | Rate limiting, quota, logging for LLM calls | When multiple teams share one AOAI resource |
| **Azure Entra ID** | Identity and access management | When auth is required for the demo/POC itself |

---

## Model Selection Decision Tree

```
Client PRD mentions...
│
├── Real-time conversation or chat?
│   └── GPT-4o (default)
│
├── Long documents > 100 pages?
│   └── GPT-4o with 128k context window
│
├── Image or screenshot analysis?
│   └── GPT-4o (vision-enabled)
│
├── High volume, low-cost inference?
│   └── GPT-4o-mini (with approval)
│
├── Embeddings for search?
│   └── text-embedding-3-large (default) or text-embedding-3-small (cost-sensitive)
│
└── Custom behavior / fine-tuning required?
    └── Ask user — this gates the timeline significantly
```

---

## Reusable Reasoning Patterns

### Pattern 1 — Env Contract First
Before writing any agent code, define the full `.env.example`:

```bash
# Azure OpenAI
AOAI_ENDPOINT=https://<resource-name>.openai.azure.com/
AOAI_API_KEY=<your-key>
AOAI_API_VERSION=2024-08-01-preview
AOAI_DEPLOYMENT=gpt-4o
AOAI_EMBEDDING_DEPLOYMENT=text-embedding-3-large

# Azure AI Search (if RAG layer active)
SEARCH_ENDPOINT=https://<resource-name>.search.windows.net
SEARCH_API_KEY=<your-key>
SEARCH_INDEX_NAME=<index-name>

# Azure Document Intelligence (if Ingestion layer active)
DOCINTEL_ENDPOINT=https://<resource-name>.cognitiveservices.azure.com/
DOCINTEL_API_KEY=<your-key>

# Application
LOG_LEVEL=INFO
CHUNK_SIZE=1000
CHUNK_OVERLAP=200
```

All env vars use the convention `<SERVICE_PREFIX>_<PARAMETER>`.

### Pattern 2 — Kernel Bootstrap Module
Create a shared `kernel_factory.py` that all agents import:

```python
# agents/shared/kernel_factory.py
import os
import semantic_kernel as sk
from semantic_kernel.connectors.ai.open_ai import AzureChatCompletion, AzureTextEmbedding
from dotenv import load_dotenv

load_dotenv()

def create_kernel(service_id: str = "gpt4o") -> sk.Kernel:
    kernel = sk.Kernel()
    kernel.add_service(
        AzureChatCompletion(
            service_id=service_id,
            deployment_name=os.getenv("AOAI_DEPLOYMENT"),
            endpoint=os.getenv("AOAI_ENDPOINT"),
            api_key=os.getenv("AOAI_API_KEY"),
        )
    )
    return kernel

def create_embedding_service() -> AzureTextEmbedding:
    return AzureTextEmbedding(
        deployment_name=os.getenv("AOAI_EMBEDDING_DEPLOYMENT"),
        endpoint=os.getenv("AOAI_ENDPOINT"),
        api_key=os.getenv("AOAI_API_KEY"),
    )
```

### Pattern 3 — Connectivity Smoke Test
Always create a minimal connectivity test before building agents:

```python
# tests/test_foundation.py
import asyncio
import os
from agents.shared.kernel_factory import create_kernel

async def test_aoai_connection():
    kernel = create_kernel()
    result = await kernel.invoke_prompt("Say 'connection confirmed' and nothing else.")
    assert "confirmed" in str(result).lower(), f"Unexpected response: {result}"
    print("✓ Azure OpenAI connection verified")

if __name__ == "__main__":
    asyncio.run(test_aoai_connection())
```

---

## Key Risks and Mitigations

| Risk | Mitigation |
|------|-----------|
| API quota exhaustion during demo | Request quota increase 48h before demo date |
| Model version deprecation mid-project | Pin `AOAI_API_VERSION` in .env, never use "latest" |
| Region availability for new models | Check Azure OpenAI model availability map before committing to a region |
| Cross-tenant auth issues | Use Managed Identity in POC, document the RBAC assignments required |

---

## Checklist — Layer Complete

- [ ] `.env.example` documents all required variables
- [ ] `kernel_factory.py` shared module exists and is imported by all agents
- [ ] Foundation smoke test passes
- [ ] No API keys appear in any committed code file
- [ ] Model deployment name confirmed against actual Azure resource
