# Agent Team Manifest Template
# Copy and complete this file for each new client project

## Project Identity

**Project Name:** [Client Name] — [Use Case Description]
**Classification:** Demo | POC
**Architecture Pattern:** A | B | C | D | E (see master-prompt.md Step 3)
**Target Date:** [Demo or POC delivery date]
**Primary Contact:** [Client stakeholder name and role]

---

## Pattern Description

[One paragraph describing the client's use case and why this pattern was selected.
Include the key technical challenge and how the pattern addresses it.]

---

## Active Agent Team

Check all agents activated for this project:

| Agent | Layer | Active? | Justification |
|-------|-------|---------|---------------|
| data-engineer | 02 — Data & Ingestion | [ ] | |
| rag-engineer | 03 — Knowledge & Retrieval | [ ] | |
| orchestration-engineer | 04 — Agent Orchestration | [x] | Always active |
| tool-engineer | 05 — Tool & Plugin | [ ] | |
| ux-engineer | 06 — UX & Interface | [x] | Always active |
| safety-engineer | 07 — Safety & Evaluation | [x] | Always active |

---

## Architecture Diagram

```
[User] → [UX Interface]
              ↓
         [Orchestrator]
         /     |      \
   [Safety] [RAG]  [Tools]
              ↓
         [LLM (GPT-4o)]
              ↓
         [Safety Filter]
              ↓
         [UX Interface] → [User]
```

Replace this ASCII diagram with the actual topology for this project.

---

## Data Sources

| Source | Format | Volume | Update Frequency | Sensitivity |
|--------|--------|--------|-----------------|-------------|
| [Source 1] | PDF / Word / etc. | [count] | [static/weekly/realtime] | [public/internal/confidential] |

---

## Tools Required

| Tool Name | Domain | Auth Method | Live Available? | Mock Available? |
|-----------|--------|-------------|-----------------|-----------------|
| [tool_name] | [domain] | [Bearer/API key/None] | [ ] | [ ] |

---

## Environment Variables Required

Copy from relevant agent READMEs. Compile the full list here:

```bash
# Foundation
AOAI_ENDPOINT=
AOAI_API_KEY=
AOAI_API_VERSION=2024-08-01-preview
AOAI_DEPLOYMENT=gpt-4o
AOAI_EMBEDDING_DEPLOYMENT=text-embedding-3-large

# Knowledge & Retrieval (if RAG active)
SEARCH_ENDPOINT=
SEARCH_API_KEY=
SEARCH_INDEX_NAME=

# Data Ingestion (if active)
DOCINTEL_ENDPOINT=
DOCINTEL_API_KEY=

# Safety
CONTENT_SAFETY_ENDPOINT=
CONTENT_SAFETY_API_KEY=
SAFETY_BLOCK_THRESHOLD=4

# Tools (add per tool)
[SERVICE]_API_ENDPOINT=
[SERVICE]_API_KEY=

# Application
LOG_LEVEL=INFO
CHUNK_SIZE=1000
CHUNK_OVERLAP=200
USE_MOCK_TOOLS=true
```

---

## Key Risk Register

| Risk | Probability | Impact | Mitigation | Owner |
|------|-------------|--------|-----------|-------|
| Retrieval quality below threshold | Medium | High | Run eval 2 days before demo | RAG Engineer |
| API quota exhaustion | Low | High | Request increase 48h prior | Platform |
| Client network blocks Azure | Low | Critical | Test on client network day before | UX Engineer |
| Hallucination on sparse data | Medium | High | Strict system prompt + groundedness eval | Safety Engineer |

---

## Quality Gate Sign-Off

Complete before delivering demo or POC:

**Technical gates:**
- [ ] Smoke test passes (`python tests/smoke_test.py`)
- [ ] Retrieval precision ≥ 0.70 on evaluation set
- [ ] Groundedness score ≥ 3.5 (demo) or ≥ 4.0 (POC)
- [ ] Relevance score ≥ 3.5 (demo) or ≥ 4.0 (POC)
- [ ] Content safety tested with 5 adversarial inputs

**Delivery gates:**
- [ ] `.env.example` complete — no missing variables
- [ ] Client branding applied to UX (logo, colors, name)
- [ ] Suggested questions customized to client domain
- [ ] All agent READMEs updated with project-specific instructions
- [ ] Demo data contains no real PII
- [ ] No hardcoded secrets in any file

**Sign-off:**

Architect: _____________________ Date: ___________
