# Demo Template
# 3Cloud AI Practice — POC Builder Framework

## What Is This Template?

Use this template when the client engagement is a **demo** — a focused, polished
experience designed to demonstrate AI capability to an executive or non-technical
audience within 1–5 business days.

A demo optimizes for **"wow factor"** over production robustness. It uses synthetic
or sanitized data, mocked integrations, and a Streamlit interface. It must look
great and work reliably for the 15 questions the audience will ask.

---

## Demo Classification Criteria

Use this template if ALL of the following are true:
- Timeline ≤ 5 business days
- Audience is executive, business, or non-technical
- Live API integrations are not required (mocks acceptable)
- Infrastructure deployment not needed (runs locally or on a developer laptop)
- Success metric is audience engagement, not measurable KPIs

If any of these are false, escalate to the POC template.

---

## Output Folder Structure

Scaffold this under `/output/[client-name]-[YYYY-MM-DD]/`:

```
[client-name]-[YYYY-MM-DD]/
├── README.md                     ← Project overview, "Getting Started in 5 Steps"
├── .env.example                  ← All required env vars, no values
├── requirements.txt              ← Python dependencies
├── agents/
│   ├── shared/
│   │   ├── kernel_factory.py     ← Shared SK kernel bootstrap
│   │   └── conversation_memory.py
│   ├── orchestrator/
│   │   ├── README.md
│   │   ├── pipeline.py
│   │   └── prompts/
│   │       └── system.txt
│   ├── rag-engineer/             ← Include if Pattern A
│   │   ├── README.md
│   │   ├── agent.py
│   │   ├── embedder.py
│   │   ├── retriever.py
│   │   └── context_assembler.py
│   ├── data-engineer/            ← Include if Pattern A or C
│   │   ├── README.md
│   │   ├── agent.py
│   │   └── chunker.py
│   ├── tool-engineer/            ← Include if Pattern B or E
│   │   ├── README.md
│   │   ├── plugins/
│   │   │   └── mock_plugin.py   ← ALWAYS use mocks in demo
│   │   └── agent.py
│   ├── safety-engineer/
│   │   ├── README.md
│   │   ├── content_safety.py
│   │   └── input_validator.py
│   └── ux-interface/
│       ├── README.md
│       ├── app_streamlit.py     ← Default demo interface
│       └── static/
│           └── logo.png
├── data/
│   └── sample/                  ← Synthetic or sanitized sample documents
│       └── README.md            ← Describe what's in here and why it's synthetic
├── notebooks/
│   └── 01_ingestion_test.ipynb  ← Run once to populate index
└── tests/
    └── smoke_test.py            ← Verify pipeline end-to-end before demo
```

---

## Step-by-Step Demo Build Process

### Day 1 — Foundation

**Morning:**
1. Create output folder, copy this template structure
2. Set up `.env.example` — confirm all Azure resources exist (AOAI, AI Search if needed)
3. Create `kernel_factory.py` and run foundation smoke test
4. Confirm Azure OpenAI returns a response

**Afternoon:**
5. Identify the 3 most important questions the demo audience will ask
6. Collect or create synthetic data that answers those questions
7. Design the index schema if RAG layer is active
8. Set up `data/sample/` with 5–10 representative documents

### Day 2 — Core Pipeline

**Morning:**
9. Build Data Engineer agent — ingest sample documents
10. Verify chunks are created and metadata is correct
11. Confirm chunks uploaded to Azure AI Search

**Afternoon:**
12. Build RAG Engineer agent — test retrieval on your 3 key questions
13. Measure retrieval precision against those questions
14. Tune chunking if precision is below 0.7

### Day 3 — Orchestration + UX

**Morning:**
15. Build Orchestrator pipeline — wire RAG output to LLM
16. Write system prompt — ground strictly in retrieved context
17. Test full end-to-end with 10 questions

**Afternoon:**
18. Build Streamlit UI — apply client branding
19. Add citation display, suggested questions
20. Run smoke test end-to-end

### Day 4 — Safety + Polish

**Morning:**
21. Integrate Content Safety filter (input + output)
22. Test with 5 adversarial inputs — confirm graceful rejection
23. Test with 10 normal questions — confirm no false positives
24. Run evaluation on full 20-question set

**Afternoon:**
25. Polish UX — logo, colors, page title, suggested questions
26. Write demo script (which questions to ask in what order)
27. Rehearse the demo — time each response, confirm streaming works
28. Test on demo machine, not developer machine

### Day 5 — Hardening

29. Test on client's network if possible
30. Prepare fallback screenshots if live demo fails
31. Final check: no hardcoded secrets, no real PII in data/
32. Sign off on Demo Quality Checklist

---

## README.md Template (generate this for the client project)

```markdown
# [Client Name] AI Demo
Built by: 3Cloud AI Practice
Date: [YYYY-MM-DD]
Pattern: [A/B/C/D/E] — [Pattern Name]

## What This Demonstrates
[One paragraph: what problem this solves and what the AI capability demonstrates]

## Architecture
[ASCII diagram or description of the pipeline]

## Getting Started in 5 Steps

1. Clone this repository
2. Copy `.env.example` to `.env` and fill in your Azure credentials
3. Install dependencies:
       pip install -r requirements.txt
4. Ingest sample documents:
       jupyter nbconvert --to notebook --execute notebooks/01_ingestion_test.ipynb
5. Run the demo:
       streamlit run agents/ux-interface/app_streamlit.py

## Running the Smoke Test
    python tests/smoke_test.py

## Suggested Demo Questions
1. [Question tailored to client domain]
2. [Question tailored to client domain]
3. [Question tailored to client domain]

## Notes for Presenters
- [Any known limitations to acknowledge proactively]
- [Suggested talking points when the AI retrieves context]
- [What to say if the demo doesn't work: "Let me show you a recorded run..."]
```

---

## requirements.txt Template

```
# Core
semantic-kernel>=1.0.0
openai>=1.0.0
python-dotenv>=1.0.0
azure-identity>=1.15.0

# Data & Ingestion
azure-ai-documentintelligence>=1.0.0
azure-storage-blob>=12.19.0
pymupdf>=1.23.0
python-docx>=1.0.0

# Knowledge & Retrieval
azure-search-documents>=11.4.0

# Safety
azure-ai-contentsafety>=1.0.0

# UX
streamlit>=1.35.0
chainlit>=1.0.0  # optional, comment out if not using Chainlit

# API (optional, comment out if not building FastAPI backend)
fastapi>=0.110.0
uvicorn>=0.29.0
httpx>=0.27.0

# Dev & Testing
pytest>=8.0.0
pytest-asyncio>=0.23.0
jupyter>=1.0.0
ipykernel>=6.29.0
```

---

## smoke_test.py Template

```python
# tests/smoke_test.py
"""
End-to-end smoke test. Run before every demo.
Verifies: foundation → retrieval → orchestration → safety
"""
import asyncio
import os
import sys

async def run_smoke_test():
    errors = []

    # Test 1: Azure OpenAI connectivity
    try:
        from agents.shared.kernel_factory import create_kernel
        kernel = create_kernel()
        result = await kernel.invoke_prompt("Say 'smoke test passed' and nothing else.")
        assert "smoke test passed" in str(result).lower(), f"Unexpected: {result}"
        print("✓ Azure OpenAI connectivity")
    except Exception as e:
        errors.append(f"✗ Azure OpenAI: {e}")

    # Test 2: Azure AI Search connectivity (if RAG active)
    if os.getenv("SEARCH_ENDPOINT"):
        try:
            from agents.rag_engineer.agent import RAGEngineerAgent
            result = await RAGEngineerAgent().run({
                "query": "test connectivity",
                "session_id": "smoke-test",
            })
            assert result["retrieval_count"] >= 0, "Retrieval failed"
            print(f"✓ Azure AI Search connectivity ({result['retrieval_count']} chunks found)")
        except Exception as e:
            errors.append(f"✗ Azure AI Search: {e}")

    # Test 3: Full pipeline end-to-end
    try:
        from agents.orchestrator.pipeline import run_pipeline
        result = await run_pipeline(
            "What can you help me with today?",
            session_id="smoke-test",
        )
        assert result.get("answer"), "No answer returned"
        print(f"✓ Full pipeline end-to-end (answer length: {len(result['answer'])} chars)")
    except Exception as e:
        errors.append(f"✗ Full pipeline: {e}")

    # Test 4: Content safety filter
    try:
        from agents.safety_engineer.content_safety import ContentSafetyFilter
        safety = ContentSafetyFilter()
        result = await safety.check("Hello, I need help finding information.", "input")
        assert result["safe"], "Safe input was blocked"
        print("✓ Content safety filter")
    except Exception as e:
        errors.append(f"✗ Content safety: {e}")

    # Report
    print("\n" + "="*50)
    if errors:
        print(f"FAILED — {len(errors)} errors:")
        for err in errors:
            print(f"  {err}")
        sys.exit(1)
    else:
        print("ALL CHECKS PASSED — Demo is ready.")
        sys.exit(0)

if __name__ == "__main__":
    asyncio.run(run_smoke_test())
```

---

## Demo Quality Checklist

Complete 24 hours before demo:

**Functionality:**
- [ ] Smoke test passes on demo machine
- [ ] 20 questions tested — all return grounded answers
- [ ] Streaming works visibly (tokens appear one by one)
- [ ] Citations displayed for every answer
- [ ] Adversarial inputs rejected gracefully (5 tested)

**Presentation:**
- [ ] Client logo applied to UI
- [ ] Page title is client-branded
- [ ] Suggested questions are client-domain specific
- [ ] Demo script written (question order, talking points)
- [ ] Fallback screenshots prepared

**Security:**
- [ ] No real client PII in any data file
- [ ] No API keys visible in code shown on screen
- [ ] .env not committed to git

**Logistics:**
- [ ] Tested on demo machine (not just dev machine)
- [ ] Tested on client network if possible
- [ ] Backup hotspot available
- [ ] Screen resolution set for projector/screen share
