# POC Template
# 3Cloud AI Practice — POC Builder Framework

## What Is This Template?

Use this template when the engagement is a **Proof of Concept (POC)** — a technically
rigorous evaluation of an AI capability against real or representative client data, with
measurable success criteria and real (not mocked) integrations.

A POC optimizes for **measured quality and production extensibility** over presentation
polish. It uses real data pipelines, live API integrations, Azure-deployed infrastructure,
and documented evaluation metrics.

---

## POC Classification Criteria

Use this template if ANY of the following are true:
- Timeline is 1–4 weeks
- Audience includes architects, engineers, or technical evaluators
- Real client data (even anonymized) is being used
- Live API integrations are required
- Azure deployment is required (not just local)
- Success requires measured metrics (accuracy, latency, cost)
- POC results will inform a production decision

---

## Output Folder Structure

Scaffold this under `/output/[client-name]-[YYYY-MM-DD]/`:

```
[client-name]-[YYYY-MM-DD]/
├── README.md                       ← Project brief, architecture, run instructions
├── .env.example                    ← All env vars, no values
├── .env.test.example               ← Separate test env (different index, no prod data)
├── requirements.txt
├── pyproject.toml                  ← Project metadata, tool config
│
├── agents/
│   ├── shared/
│   │   ├── kernel_factory.py
│   │   ├── conversation_memory.py
│   │   ├── retry.py               ← Exponential backoff utility
│   │   └── logging_config.py      ← Structured logging to App Insights
│   │
│   ├── data-engineer/
│   │   ├── README.md
│   │   ├── agent.py
│   │   ├── chunker.py
│   │   ├── doc_intel_extractor.py
│   │   ├── blob_uploader.py
│   │   ├── index_uploader.py
│   │   ├── metadata_enricher.py
│   │   ├── dedup_checker.py
│   │   └── tests/
│   │
│   ├── rag-engineer/
│   │   ├── README.md
│   │   ├── agent.py
│   │   ├── index_manager.py
│   │   ├── embedder.py
│   │   ├── retriever.py
│   │   ├── context_assembler.py
│   │   ├── eval_retrieval.py
│   │   └── tests/
│   │       └── eval_dataset.json  ← 20+ question evaluation set
│   │
│   ├── orchestrator/
│   │   ├── README.md
│   │   ├── agent.py
│   │   ├── pipeline.py
│   │   ├── intent_classifier.py
│   │   ├── conversation_memory.py
│   │   ├── prompts/
│   │   │   ├── system.txt
│   │   │   └── intent_classifier.txt
│   │   └── tests/
│   │
│   ├── tool-engineer/             ← Include if agentic or integration pattern
│   │   ├── README.md
│   │   ├── agent.py
│   │   ├── plugins/
│   │   │   ├── [domain]_plugin.py   ← Live plugin (real API)
│   │   │   └── mock_plugin.py       ← Mock (always keep)
│   │   └── tests/
│   │       └── TOOL_INVENTORY.md
│   │
│   ├── safety-engineer/
│   │   ├── README.md
│   │   ├── content_safety.py
│   │   ├── input_validator.py
│   │   ├── evaluators.py
│   │   ├── eval_runner.py
│   │   ├── prompts/
│   │   │   ├── groundedness_judge.txt
│   │   │   └── relevance_judge.txt
│   │   └── tests/
│   │       └── eval_datasets/
│   │           └── eval_set.json    ← 20+ cases
│   │
│   └── ux-interface/
│       ├── README.md
│       ├── app_streamlit.py        ← Optional: keep for internal review sessions
│       ├── api.py                  ← Primary: REST API for integration
│       ├── components/
│       └── tests/
│           └── test_api.py
│
├── tools/                          ← Azure Functions (C# .NET 8)
│   └── [ToolName]/
│       ├── [ToolName].csproj
│       ├── Functions/
│       ├── Models/
│       ├── Services/
│       ├── Program.cs
│       └── local.settings.json.example
│
├── data/
│   ├── sample/                     ← Sanitized representative samples only
│   │   └── README.md               ← Confirm: no real PII, no client secrets
│   └── eval/                       ← Evaluation datasets
│       └── README.md
│
├── notebooks/
│   ├── 01_ingestion_pipeline.ipynb ← Run once or on schedule
│   ├── 02_retrieval_evaluation.ipynb
│   └── 03_quality_metrics.ipynb    ← Final quality gate report
│
├── scripts/
│   ├── create_index.py             ← One-time index setup
│   ├── run_ingestion.py            ← Batch ingestion entry point
│   └── run_evaluation.py           ← Evaluation entry point
│
└── tests/
    ├── smoke_test.py               ← Pre-demo/delivery check
    ├── integration/
    │   └── test_pipeline_integration.py
    └── unit/
        └── test_chunker.py
```

---

## POC Build Process by Week

### Week 1 — Foundation, Data, and Retrieval

**Days 1–2: Foundation**
1. Project setup — folder structure, git, `.env.example`
2. Azure resource verification — AOAI, AI Search, Doc Intelligence, Content Safety
3. Foundation smoke test passes
4. Define success metrics with client (groundedness target, latency target, use cases)

**Days 3–5: Data & Ingestion**
5. Data Engineer agent — full implementation
6. Ingest all available representative documents
7. Validate chunk quality on 10 sample queries
8. Confirm metadata completeness (source, page, section, timestamp)

**Days 6–7: RAG & Index**
9. RAG Engineer agent — index schema, embeddings, hybrid search
10. Retrieval evaluation — run `02_retrieval_evaluation.ipynb`
11. Target: retrieval precision ≥ 0.70

### Week 2 — Orchestration, Tools, and Safety

**Days 8–10: Orchestration**
12. Orchestrator pipeline — sequential pipeline implementation
13. System prompt tuning against real queries
14. Conversation memory implementation
15. Streaming endpoint working

**Days 11–12: Tools (if applicable)**
16. Tool Engineer — implement live plugins (real API connections)
17. Error handling, retry logic, mock fallback
18. Tool schema reviewed against LLM behavior in practice

**Days 13–14: Safety**
19. Content Safety filter — input + output
20. Prompt injection validator
21. Adversarial testing — 10 inputs
22. Evaluation dataset — 20 questions against real data

### Week 3 — Integration, UX, and Evaluation

**Days 15–17: Integration**
23. FastAPI REST API — full implementation
24. Authentication (if required — confirm with client)
25. Integration test against client's test environment

**Days 18–19: UX**
26. Streamlit or Chainlit for review sessions
27. Client branding applied
28. End-to-end user testing with 3 representative users

**Days 20–21: Evaluation and Documentation**
29. Full evaluation run — `03_quality_metrics.ipynb`
30. Quality gate sign-off (see checklist below)
31. Architecture documentation complete

### Week 4 — Hardening and Handoff (if timeline allows)

32. Performance testing — concurrent user load
33. Cost analysis — token usage and projected monthly cost
34. Azure deployment (if approved) — Container Apps or App Service
35. Handoff package — README, architecture docs, next steps

---

## README.md Template (generate this for the client project)

```markdown
# [Client Name] AI POC
Built by: 3Cloud AI Practice
Delivery Date: [YYYY-MM-DD]
Pattern: [A/B/C/D/E] — [Pattern Name]

## Business Problem
[One paragraph: what problem the client is solving and why AI is the right approach]

## Solution Architecture
[ASCII diagram or Mermaid diagram of the full pipeline]

## Success Metrics
| Metric | Target | Achieved |
|--------|--------|---------|
| Groundedness score | ≥ 4.0 / 5.0 | [TBD] |
| Relevance score | ≥ 4.0 / 5.0 | [TBD] |
| Citation accuracy | ≥ 90% | [TBD] |
| P95 response latency | ≤ 5 seconds | [TBD] |

## Getting Started

### Prerequisites
- Python 3.11+
- Azure subscription with AOAI, AI Search, Document Intelligence, Content Safety

### Setup

1. Copy environment files:
       cp .env.example .env
       # Fill in your Azure credentials

2. Install dependencies:
       pip install -r requirements.txt

3. Create the AI Search index:
       python scripts/create_index.py

4. Run ingestion pipeline:
       python scripts/run_ingestion.py --source data/sample/

5. Verify setup:
       python tests/smoke_test.py

6. Launch the API:
       uvicorn agents.ux_interface.api:app --reload

## Running Evaluations
    python scripts/run_evaluation.py \
        --eval-dataset agents/safety-engineer/tests/eval_datasets/eval_set.json

## API Documentation
Interactive docs available at: http://localhost:8000/docs

## Architecture Decisions
[Document why each architectural choice was made — pattern selected, tier chosen, etc.]

## Known Limitations
[Be honest about what the POC does not cover]

## Recommended Next Steps for Production
[Three to five concrete recommendations for escalating to production]
```

---

## pyproject.toml Template

```toml
[project]
name = "[client-name]-ai-poc"
version = "0.1.0"
description = "[Client Name] AI POC — 3Cloud AI Practice"
requires-python = ">=3.11"

[tool.pytest.ini_options]
asyncio_mode = "auto"
testpaths = ["tests", "agents"]
python_files = ["test_*.py"]
python_functions = ["test_*"]

[tool.ruff]
line-length = 100
target-version = "py311"
```

---

## POC Quality Gate

Must pass before handoff to client:

**Retrieval Quality:**
- [ ] Retrieval precision@5 ≥ 0.70 on evaluation set
- [ ] Groundedness score ≥ 4.0 on evaluation set
- [ ] Relevance score ≥ 4.0 on evaluation set
- [ ] Citation accuracy ≥ 90% on evaluation set

**Technical Quality:**
- [ ] Smoke test passes
- [ ] All integration tests pass
- [ ] P95 response latency ≤ 5 seconds (measured, not estimated)
- [ ] No hardcoded secrets in any file
- [ ] Streaming implemented for all user-facing endpoints

**Safety:**
- [ ] Content safety applied to all inputs and outputs
- [ ] 10 adversarial inputs tested — all rejected gracefully
- [ ] No false positives on 20 normal test queries
- [ ] No real PII in any committed data file

**Documentation:**
- [ ] README has "Getting Started in 5 Steps" that actually works
- [ ] All env vars in `.env.example` with descriptions
- [ ] Architecture diagram accurate and current
- [ ] Evaluation results documented with achieved metrics
- [ ] Known limitations documented honestly

**Handoff:**
- [ ] Client can stand up the POC from README alone
- [ ] Recommended next steps for production documented
- [ ] Cost estimate for 12-month production run provided
- [ ] 3Cloud contact information included for questions

---

## Cost Estimation Template

Document before handoff:

```markdown
## Estimated Monthly Cost (Production)

Assumptions: [# users], [# queries/day], [avg document length]

| Service | Unit | Volume | Monthly Cost |
|---------|------|--------|-------------|
| Azure OpenAI GPT-4o | per 1M tokens | [estimate] | $[X] |
| Azure OpenAI Embeddings | per 1M tokens | [estimate] | $[X] |
| Azure AI Search (Standard S1) | per month | 1 instance | $[X] |
| Azure Document Intelligence | per page | [estimate] | $[X] |
| Azure Content Safety | per 1K calls | [estimate] | $[X] |
| Azure Container Apps | per vCPU-hr | [estimate] | $[X] |
| **Total Estimated** | | | **$[X]/month** |

Note: Costs are estimates. Actual costs depend on query volume and token usage.
Recommend Azure Cost Management alerts at 80% of budget threshold.
```
