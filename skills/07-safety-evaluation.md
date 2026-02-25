# Skill: Safety & Evaluation Layer
# AI Engineering Layer 7 of 7

## Purpose

The Safety & Evaluation layer ensures that what the AI builds actually works, stays within
safe boundaries, and can be measured. It covers content filtering for responsible AI,
automated evaluation of answer quality, and the quality gates that must pass before
a demo or POC is considered complete.

This layer is not optional. Skipping safety for demos has ended client relationships.
Skipping evaluation means you don't know if your RAG pipeline is actually grounded.

---

## Azure Services

| Service | Role | When to Use |
|---------|------|-------------|
| **Azure AI Content Safety** | Real-time content filtering (input + output) | Always when output is user-facing or customer-facing |
| **Azure OpenAI Built-in Filters** | Baseline safety on AOAI endpoint | Always — configure, don't just accept defaults |
| **Azure AI Foundry Evaluations** | Automated RAG quality metrics | POC quality gates |
| **Azure Monitor / App Insights** | Log safety events and filter triggers | Always in POC |
| **Azure AI Foundry Prompt Flow** | Trace agent execution for debugging | When pipeline has >3 agents |

---

## Content Safety Integration Pattern

Apply content safety to all external-facing inputs and outputs:

```python
# agents/safety-engineer/content_safety.py
import os
from azure.ai.contentsafety import ContentSafetyClient
from azure.ai.contentsafety.models import AnalyzeTextOptions, TextCategory
from azure.core.credentials import AzureKeyCredential

class ContentSafetyFilter:
    """
    Screens text for harmful content before passing to agents or returning to users.
    Categories: Hate, SelfHarm, Sexual, Violence (each 0-7 severity).
    Default block threshold: severity >= 4.
    """

    BLOCK_THRESHOLD = int(os.getenv("SAFETY_BLOCK_THRESHOLD", "4"))

    def __init__(self):
        self.client = ContentSafetyClient(
            endpoint=os.getenv("CONTENT_SAFETY_ENDPOINT"),
            credential=AzureKeyCredential(os.getenv("CONTENT_SAFETY_API_KEY")),
        )

    async def check(self, text: str, context: str = "output") -> dict:
        """
        Returns: {"safe": bool, "reason": str | None, "categories": dict}
        """
        try:
            response = self.client.analyze_text(
                AnalyzeTextOptions(
                    text=text[:10000],  # API limit
                    categories=[
                        TextCategory.HATE,
                        TextCategory.SELF_HARM,
                        TextCategory.SEXUAL,
                        TextCategory.VIOLENCE,
                    ],
                )
            )

            categories = {}
            blocked_categories = []

            for result in response.categories_analysis:
                categories[result.category] = result.severity
                if result.severity >= self.BLOCK_THRESHOLD:
                    blocked_categories.append(f"{result.category} (severity: {result.severity})")

            if blocked_categories:
                return {
                    "safe": False,
                    "reason": f"Content blocked: {', '.join(blocked_categories)}",
                    "categories": categories,
                }

            return {"safe": True, "reason": None, "categories": categories}

        except Exception:
            # Fail open for availability; log the failure
            return {"safe": True, "reason": None, "categories": {}, "warning": "Safety check failed"}

    def safe_response(self, blocked_reason: str, context: str = "output") -> str:
        """Return a user-appropriate message when content is blocked."""
        return (
            "I'm not able to respond to that request. "
            "If you believe this is an error, please rephrase your question."
        )
```

Usage in the orchestration pipeline:

```python
safety = ContentSafetyFilter()

# Check user input
input_check = await safety.check(user_query, context="input")
if not input_check["safe"]:
    return safety.safe_response(input_check["reason"], "input")

# ... run pipeline ...

# Check agent output before returning to user
output_check = await safety.check(answer, context="output")
if not output_check["safe"]:
    return safety.safe_response(output_check["reason"], "output")
```

---

## RAG Evaluation Metrics

For any RAG-based demo or POC, measure these four metrics before sign-off:

### Metric 1 — Groundedness
Does the answer stay within the retrieved context, or does it invent facts?

```python
# Prompt for groundedness evaluation (use GPT-4o as judge)
GROUNDEDNESS_PROMPT = """
You are evaluating whether an AI answer is grounded in the provided context.

Context:
{context}

Answer:
{answer}

Rate groundedness from 1-5:
5 = Every claim in the answer is supported by the context
4 = Mostly grounded; one minor extrapolation
3 = Mixed; some claims supported, some not
2 = Mostly not grounded
1 = Answer ignores or contradicts the context

Respond with ONLY the number and one sentence explanation.
"""
```

Target: Average groundedness >= 4.0 on evaluation set.

### Metric 2 — Relevance
Does the answer actually address what the user asked?

Target: Average relevance >= 4.0 on evaluation set.

### Metric 3 — Retrieval Precision
Of the top-5 chunks retrieved, how many were actually relevant?

Target: Precision@5 >= 0.7.

### Metric 4 — Citation Accuracy
Do the cited sources actually contain the information cited?

Target: Citation accuracy >= 0.9.

---

## Evaluation Harness Pattern

```python
# notebooks/03_evaluation.ipynb
import asyncio
from agents.orchestrator.pipeline import run_pipeline
from agents.safety_engineer.evaluators import (
    groundedness_score,
    relevance_score,
    citation_accuracy_score,
)

# Define evaluation dataset (minimum 20 questions for a POC)
eval_dataset = [
    {
        "question": "What is the refund policy for damaged items?",
        "expected_answer_keywords": ["30 days", "receipt", "original packaging"],
        "expected_source": "return_policy_v2.pdf",
    },
    # ... more test cases
]

async def run_evaluation():
    results = []
    for case in eval_dataset:
        result = await run_pipeline(case["question"], session_id="eval")

        scores = {
            "question": case["question"],
            "groundedness": await groundedness_score(result["answer"], result.get("context", "")),
            "relevance": await relevance_score(case["question"], result["answer"]),
            "citation_correct": any(case["expected_source"] in str(c) for c in result.get("citations", [])),
        }
        results.append(scores)

    avg_groundedness = sum(r["groundedness"] for r in results) / len(results)
    avg_relevance = sum(r["relevance"] for r in results) / len(results)
    citation_pct = sum(r["citation_correct"] for r in results) / len(results)

    print(f"Groundedness:      {avg_groundedness:.2f} / 5.0  (target: ≥ 4.0)")
    print(f"Relevance:         {avg_relevance:.2f} / 5.0  (target: ≥ 4.0)")
    print(f"Citation Accuracy: {citation_pct:.1%}      (target: ≥ 90%)")

    return results

asyncio.run(run_evaluation())
```

---

## Prompt Injection Defense

Add input validation to guard against prompt injection attacks:

```python
# agents/shared/input_validator.py
import re

INJECTION_PATTERNS = [
    r"ignore (all )?(previous|above|prior) instructions",
    r"you are now",
    r"forget (everything|all)",
    r"act as (if you are|a)",
    r"system prompt",
    r"jailbreak",
]

def check_injection(text: str) -> bool:
    """Returns True if potential injection detected."""
    text_lower = text.lower()
    return any(re.search(pattern, text_lower) for pattern in INJECTION_PATTERNS)

def validate_user_input(text: str) -> tuple[bool, str]:
    """Returns (is_valid, rejection_reason)."""
    if len(text) > 4000:
        return False, "Input exceeds maximum length"
    if check_injection(text):
        return False, "Input contains disallowed patterns"
    return True, None
```

---

## Demo-Day Safety Checklist

Run this 24 hours before any live demo:

- [ ] Content safety filter applied to inputs and outputs
- [ ] Tested with 5 adversarial inputs — confirm graceful rejection
- [ ] Groundedness score >= 4.0 on evaluation set
- [ ] Relevance score >= 4.0 on evaluation set
- [ ] No hardcoded secrets in any file that will be shown on screen
- [ ] Demo data contains no real PII (use synthetic names/numbers)
- [ ] Fallback message configured for when Azure services are unavailable

---

## Key Risks and Mitigations

| Risk | Mitigation |
|------|-----------|
| Hallucination during live demo | Run groundedness eval; tune system prompt to strictly ground answers |
| Harmful output in front of client | Apply content safety filter to all outputs without exception |
| Prompt injection attack from audience | Input validator on all user-facing inputs |
| Safety check adds latency | Run content safety async in parallel with pipeline; add result at end |
| Low groundedness due to poor retrieval | Fix retrieval layer first — safety eval reveals retrieval bugs |

---

## Checklist — Layer Complete

- [ ] Content safety filter applied to inputs and outputs
- [ ] Block threshold configured via `SAFETY_BLOCK_THRESHOLD` env var
- [ ] User-friendly blocked content message implemented
- [ ] Prompt injection validator on all user inputs
- [ ] Evaluation dataset created (minimum 10 questions for demo, 20 for POC)
- [ ] Groundedness and relevance scores meet targets
- [ ] Demo-day safety checklist completed and signed off
