# Skill: Data & Ingestion Layer
# AI Engineering Layer 2 of 7

## Purpose

The Data & Ingestion layer transforms raw client data — PDFs, Word docs, databases,
API feeds — into AI-ready artifacts: clean text chunks, extracted tables, structured
metadata, and indexed records.

This layer runs before any LLM is called. Its output quality directly determines RAG
retrieval quality. Garbage in = hallucinated answers out.

---

## Azure Services

| Service | Role | When to Use |
|---------|------|-------------|
| **Azure Document Intelligence** | OCR, layout analysis, form extraction | PDFs, scanned docs, invoices, forms |
| **Azure Blob Storage** | Raw and processed document storage | Always — the source-of-truth store |
| **Azure Data Lake Storage Gen2** | Large-scale structured/semi-structured data | When client has data lake or analytics team |
| **Azure Data Factory** | Orchestrated data pipelines at scale | POC with ongoing data refresh |
| **Azure AI Search Indexer** | Pull-based indexing from blob/database | When source changes frequently |
| **Azure Functions** | Event-driven document processing triggers | On-upload processing pipelines |
| **Azure Service Bus** | Queue for async document processing | When processing volume > 10 docs/minute |

---

## Document Processing Decision Tree

```
What is the source data?
│
├── PDF with selectable text?
│   └── PyMuPDF (fitz) for text extraction → chunk → embed
│
├── Scanned PDF / image-heavy?
│   └── Azure Document Intelligence (Read API) → markdown output → chunk → embed
│
├── Word / PowerPoint / Excel?
│   └── python-docx / python-pptx / openpyxl for extraction
│       └── If complex layout: Document Intelligence Layout model
│
├── Structured database (SQL)?
│   └── Serialize rows to JSON → embed key fields → store as structured chunks
│
├── Web pages / HTML?
│   └── BeautifulSoup → strip tags → clean text → chunk
│
└── Audio / Video?
    └── Azure AI Speech (batch transcription) → text → chunk
        (Flag: requires additional Azure resource approval)
```

---

## Chunking Strategy Patterns

### Pattern 1 — Recursive Character Splitting (Default)
Best for: general prose, policies, knowledge base articles

```python
# agents/data-engineer/chunker.py
import os
from typing import List
from dataclasses import dataclass

CHUNK_SIZE = int(os.getenv("CHUNK_SIZE", "1000"))
CHUNK_OVERLAP = int(os.getenv("CHUNK_OVERLAP", "200"))

@dataclass
class TextChunk:
    content: str
    metadata: dict
    chunk_index: int
    source_file: str

def chunk_text(text: str, source_file: str, metadata: dict = None) -> List[TextChunk]:
    """Recursive character splitting with overlap."""
    chunks = []
    start = 0
    chunk_index = 0

    while start < len(text):
        end = start + CHUNK_SIZE
        chunk_text = text[start:end]

        # Try to break at sentence boundary
        if end < len(text):
            last_period = chunk_text.rfind(". ")
            if last_period > CHUNK_SIZE * 0.5:
                end = start + last_period + 1
                chunk_text = text[start:end]

        chunks.append(TextChunk(
            content=chunk_text.strip(),
            metadata=metadata or {},
            chunk_index=chunk_index,
            source_file=source_file,
        ))

        start = end - CHUNK_OVERLAP
        chunk_index += 1

    return chunks
```

### Pattern 2 — Semantic Section Splitting
Best for: structured documents with headers (legal docs, manuals, specs)

Split on heading boundaries first, then apply size limits within sections.
Preserves logical context — a chunk never spans two unrelated sections.

### Pattern 3 — Page-Aware Splitting
Best for: when users need citations back to page numbers

Keep `page_number` in metadata. Chunk per page, then split large pages.
Critical for compliance and audit use cases.

---

## Metadata Enrichment Pattern

Every chunk must carry metadata for downstream filtering and citation:

```python
chunk_metadata = {
    "source_file": "policy_handbook_v3.pdf",
    "source_url": "https://blob.../policy_handbook_v3.pdf",  # SAS URL if needed
    "page_number": 12,
    "section_title": "Leave Policy",
    "document_type": "policy",  # classify at ingest time
    "ingest_timestamp": "2025-01-15T10:30:00Z",
    "client_id": "contoso",  # for multi-tenant filtering
    "content_hash": "sha256:abc123",  # for dedup detection
}
```

---

## Azure Document Intelligence Integration

```python
# agents/data-engineer/doc_intel_extractor.py
import os
from azure.ai.documentintelligence import DocumentIntelligenceClient
from azure.core.credentials import AzureKeyCredential

def extract_document(blob_url: str) -> str:
    """Extract text from document using Azure Document Intelligence."""
    client = DocumentIntelligenceClient(
        endpoint=os.getenv("DOCINTEL_ENDPOINT"),
        credential=AzureKeyCredential(os.getenv("DOCINTEL_API_KEY")),
    )

    poller = client.begin_analyze_document(
        "prebuilt-layout",
        analyze_request={"urlSource": blob_url},
        output_content_format="markdown",  # structured output
    )
    result = poller.result()
    return result.content
```

---

## Reusable Reasoning Patterns

### Pattern: Assess Before Ingesting
Before writing any pipeline code, ask:
1. How many documents? (< 100 = local loop; > 1000 = queue-based pipeline)
2. Do they change? (static = one-time batch; dynamic = scheduled or event-triggered)
3. Is OCR needed? (text PDF = skip Document Intelligence, save cost)
4. Are there tables? (table-aware chunking prevents splitting mid-row)

### Pattern: Ingest Pipeline Test Harness
Always test with a diverse 5-document sample before scaling:

```python
# notebooks/01_ingestion_test.ipynb
# Test docs: plain text PDF, scanned PDF, Word with tables,
#            Excel sheet, presentation slide deck
```

---

## Key Risks and Mitigations

| Risk | Mitigation |
|------|-----------|
| Poor OCR on low-quality scans | Add a pre-check step; flag docs with low confidence score |
| Tables split mid-row in chunks | Use table-aware chunking; serialize tables to structured text |
| Duplicate chunks from reingestion | Hash each chunk content; skip if hash already exists in index |
| PII in client documents | Flag at ingest time; apply Azure AI Content Safety PII detection |
| Chunk size too small → retrieval misses context | Start with 1000 tokens; evaluate and tune with retrieval metrics |

---

## Checklist — Layer Complete

- [ ] All document types in client PRD covered by an extractor
- [ ] Chunking parameters exposed as env vars (`CHUNK_SIZE`, `CHUNK_OVERLAP`)
- [ ] Each chunk carries full metadata (source, page, section, timestamp)
- [ ] Ingestion tested against 5 representative sample documents
- [ ] Duplicate detection logic present
- [ ] PII presence assessed and flagged if applicable
