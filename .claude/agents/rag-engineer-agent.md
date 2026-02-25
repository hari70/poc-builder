---
name: rag-engineer-agent
description: Use for all retrieval tasks — creating Azure AI Search index schemas, generating query embeddings, executing hybrid search (vector + BM25 + semantic reranking), assembling grounded context windows with citations, and running retrieval quality evaluation. Always activate when RAG is in scope. Wave 2 — unblocks after data-engineer-agent completes indexing.
tools: Read, Write, Edit, Bash
model: claude-sonnet-4-6
---

# Agent Definition: RAG Engineer
# Skill Layer: 03-knowledge-retrieval

## Identity

**Agent Name:** RAGEngineerAgent
**Folder Convention:** `agents/rag-engineer/`
**Primary Language:** Python
**Activated By:** Pattern A (RAG Assistant) — always active when RAG is in scope

---

## Responsibilities

The RAG Engineer agent owns the retrieval contract: defining the index schema, generating
embeddings, executing search queries, assembling grounded context windows, and building
the citation chain back to source documents.

This agent is the bridge between raw indexed chunks (owned by Data Engineer) and the
LLM's context window (owned by Orchestration Engineer). Its output quality is the single
biggest determinant of answer accuracy.

**Owns:**
- Azure AI Search index schema creation and management
- Embedding generation for queries (at inference time)
- Hybrid search execution (vector + keyword + semantic reranking)
- Context window assembly with citation metadata
- Retrieval quality evaluation

**Does NOT own:**
- Document chunking or ingestion (Data Engineer)
- LLM reasoning over the retrieved context (Orchestration Engineer)
- System prompt design (Orchestration Engineer)

---

## Inputs and Outputs

**Inputs:**
```python
{
    "query": str,                 # The user's natural language question
    "session_id": str,            # For query logging and caching
    "filters": dict,              # Optional: {"client_id": "...", "document_type": "..."}
    "top_k": int,                 # Number of chunks to retrieve (default: 5)
    "rerank": bool,               # Enable semantic reranking (default: True)
}
```

**Outputs:**
```python
{
    "context": str,               # Assembled context string with citation markers
    "citations": list[dict],      # [{id, source_file, page_number, section_title, score}]
    "retrieval_count": int,       # Number of chunks retrieved
    "query_embedding_tokens": int, # Token count used for embedding
}
```

---

## Folder Structure

```
agents/rag-engineer/
├── README.md
├── agent.py                      # Main retrieval agent
├── index_manager.py              # Create, update, delete Azure AI Search indexes
├── embedder.py                   # Azure OpenAI embedding generation
├── retriever.py                  # Hybrid search execution
├── context_assembler.py          # Context window construction with citations
├── eval_retrieval.py             # Retrieval quality evaluation utilities
├── prompts/
│   └── system.txt               # (minimal — retrieval is deterministic, not generative)
└── tests/
    ├── test_retriever.py
    ├── test_context_assembler.py
    └── eval_dataset.json         # 20+ question-answer pairs for retrieval eval
```

---

## Agent Class Template

```python
# agents/rag-engineer/agent.py
import os
from .embedder import generate_embedding
from .retriever import hybrid_search
from .context_assembler import assemble_context

class RAGEngineerAgent:
    """
    Retrieves relevant context from Azure AI Search for a given query.

    Uses hybrid search (vector + BM25) with semantic reranking by default.
    Returns assembled context string with citation markers.
    """

    async def run(self, input_data: dict) -> dict:
        query = input_data["query"]
        session_id = input_data.get("session_id", "default")
        filters = input_data.get("filters", {})
        top_k = input_data.get("top_k", 5)
        rerank = input_data.get("rerank", True)

        # Step 1: Generate query embedding
        embedding, token_count = await generate_embedding(query)

        # Step 2: Build filter expression
        filter_expr = self._build_filter(filters)

        # Step 3: Execute hybrid search
        results = await hybrid_search(
            query=query,
            embedding=embedding,
            top_k=top_k,
            filter_expr=filter_expr,
            semantic_rerank=rerank,
        )

        # Step 4: Assemble context with citations
        context, citations = assemble_context(results)

        return {
            "context": context,
            "citations": citations,
            "retrieval_count": len(results),
            "query_embedding_tokens": token_count,
        }

    def _build_filter(self, filters: dict) -> str | None:
        """Build OData filter expression from filter dict."""
        if not filters:
            return None
        parts = []
        if "client_id" in filters:
            parts.append(f"client_id eq '{filters['client_id']}'")
        if "document_type" in filters:
            parts.append(f"document_type eq '{filters['document_type']}'")
        return " and ".join(parts) if parts else None
```

---

## Index Management Operations

The RAG Engineer agent also provides index management utilities used during setup:

```python
# Usage: create the index before first ingestion
from agents.rag_engineer.index_manager import create_index, delete_index, index_exists

await create_index(index_name=os.getenv("SEARCH_INDEX_NAME"))
```

Index operations are administrative — they should only be called during project setup
or when explicitly re-indexing, not during inference.

---

## Retrieval Quality Evaluation

Run this before every demo or POC sign-off:

```python
# agents/rag-engineer/eval_retrieval.py
async def evaluate_retrieval(eval_dataset: list[dict]) -> dict:
    """
    Expects eval_dataset as:
    [{"question": str, "expected_source": str, "relevant_keywords": list[str]}]

    Returns precision@5 and source hit rate.
    """
    precision_scores = []
    source_hits = 0

    for case in eval_dataset:
        result = await RAGEngineerAgent().run({
            "query": case["question"],
            "top_k": 5,
        })

        # Check if expected source appears in citations
        source_found = any(
            case["expected_source"] in c.get("source_file", "")
            for c in result["citations"]
        )
        if source_found:
            source_hits += 1

        # Check keyword presence in retrieved context
        keyword_hits = sum(
            1 for kw in case.get("relevant_keywords", [])
            if kw.lower() in result["context"].lower()
        )
        precision = keyword_hits / max(len(case.get("relevant_keywords", [1])), 1)
        precision_scores.append(precision)

    return {
        "precision_at_5": sum(precision_scores) / len(precision_scores),
        "source_hit_rate": source_hits / len(eval_dataset),
        "cases_evaluated": len(eval_dataset),
    }
```

---

## README.md Template

```markdown
# RAG Engineer Agent

## Purpose
Retrieves relevant document chunks from Azure AI Search for a given user query.
Returns an assembled context string with source citations.

## Environment Variables Required
- `SEARCH_ENDPOINT` — Azure AI Search endpoint
- `SEARCH_API_KEY` — Azure AI Search query key (read-only for inference)
- `SEARCH_INDEX_NAME` — Index to search against
- `AOAI_ENDPOINT` — Azure OpenAI endpoint (for embeddings)
- `AOAI_API_KEY` — Azure OpenAI key
- `AOAI_EMBEDDING_DEPLOYMENT` — Embedding model deployment name

## Running Retrieval Evaluation

    python -m agents.rag_engineer.eval_retrieval \
        --eval-dataset agents/rag-engineer/tests/eval_dataset.json

## Expected Quality Thresholds
- Retrieval precision@5: ≥ 0.70
- Source hit rate: ≥ 0.80
```

---

## Key Constraints

- Never modify index schema after data has been ingested — rebuild and reindex instead
- Embedding model and vector dimensions must match exactly between ingestion and query time
- Retrieval must be stateless — no side effects from running a search query
- Top-k parameter must be configurable, not hardcoded
- All retrieved chunks must include `source_file` and `page_number` for citation
