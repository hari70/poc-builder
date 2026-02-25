# Skill: UX & Interface Layer
# AI Engineering Layer 6 of 7

## Purpose

The UX & Interface layer is what the client's stakeholders actually see and interact with.
For a demo, it must create the "wow moment" — fast, polished, intuitive. For a POC, it
must demonstrate that the AI capability can be integrated into a real workflow.

This layer is not an afterthought. A technically perfect backend presented through a
clunky interface fails the demo. The interface *is* the product in the eyes of the room.

---

## Azure Services

| Service | Role | When to Use |
|---------|------|-------------|
| **Azure Container Apps** | Host Streamlit/Chainlit/FastAPI apps | POC and above; clean URL for client |
| **Azure Static Web Apps** | Host React/Vue frontends | When client wants a real web app |
| **Azure API Management** | Expose orchestration layer as clean REST API | When integrating into client's existing app |
| **Azure Communication Services** | Add voice/SMS/email interaction channel | If PRD mentions Teams or phone integration |
| **Azure App Service** | Host FastAPI backend | When Container Apps is over-specified |

---

## Interface Type Selection

```
Who is the demo audience?
│
├── Executives / non-technical (15-minute demo)
│   └── Streamlit — fastest to build, no HTML/CSS needed
│       → Use wide layout, large fonts, clear "Ask" button
│
├── Technical evaluators (hands-on POC)
│   └── Chainlit — purpose-built for conversational AI
│       → Supports streaming, citations, source display out of the box
│
├── Client wants to see "real app feel"
│   └── FastAPI backend + simple HTML/JS frontend
│       → Separate concerns; backend reusable; frontend swappable
│
├── Integration into existing client app
│   └── FastAPI REST API only — no frontend
│       → Client's team wraps their own UI
│
└── Microsoft Teams / M365 integration
    └── Teams Bot Framework or Copilot Studio
        (Flag: requires additional Azure resource approval)
```

---

## Streamlit Chat App Template

Best for demos. Minimal code, immediate results:

```python
# agents/ux-interface/app_streamlit.py
import streamlit as st
import asyncio
from agents.orchestrator.pipeline import run_pipeline

st.set_page_config(
    page_title="[Client Name] AI Assistant",
    page_icon="🤖",
    layout="wide",
)

st.title("[Client Name] AI Assistant")
st.caption("Powered by Azure OpenAI GPT-4o")

# Session state for chat history
if "messages" not in st.session_state:
    st.session_state.messages = []
if "session_id" not in st.session_state:
    import uuid
    st.session_state.session_id = str(uuid.uuid4())

# Display chat history
for message in st.session_state.messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])
        if message.get("citations"):
            with st.expander("Sources"):
                for c in message["citations"]:
                    st.write(f"{c['id']} — {c['source']}, Page {c.get('page', 'N/A')}")

# Chat input
if prompt := st.chat_input("Ask a question about your documents..."):
    # Show user message
    st.session_state.messages.append({"role": "user", "content": prompt})
    with st.chat_message("user"):
        st.markdown(prompt)

    # Generate response
    with st.chat_message("assistant"):
        with st.spinner("Thinking..."):
            result = asyncio.run(run_pipeline(prompt, st.session_state.session_id))

        st.markdown(result["answer"])

        if result.get("citations"):
            with st.expander("Sources"):
                for c in result["citations"]:
                    st.write(f"{c['id']} — {c['source']}, Page {c.get('page', 'N/A')}")

        st.session_state.messages.append({
            "role": "assistant",
            "content": result["answer"],
            "citations": result.get("citations", []),
        })
```

---

## Chainlit App Template

Best for technical evaluators — built-in streaming and source display:

```python
# agents/ux-interface/app_chainlit.py
import chainlit as cl
from agents.orchestrator.pipeline import run_pipeline_streaming

@cl.on_chat_start
async def start():
    cl.user_session.set("session_id", cl.context.session.id)
    await cl.Message(
        content="Hello! I'm the [Client Name] AI Assistant. Ask me anything about your documents.",
    ).send()

@cl.on_message
async def main(message: cl.Message):
    session_id = cl.user_session.get("session_id")

    msg = cl.Message(content="")
    await msg.send()

    citations = []
    async for chunk in run_pipeline_streaming(message.content, session_id):
        if chunk.get("type") == "token":
            await msg.stream_token(chunk["value"])
        elif chunk.get("type") == "citations":
            citations = chunk["value"]

    await msg.update()

    if citations:
        elements = [
            cl.Text(
                name=c["id"],
                content=f"**{c['source']}** — Page {c.get('page', 'N/A')}\n{c.get('section', '')}",
                display="inline",
            )
            for c in citations
        ]
        await cl.Message(content="Sources:", elements=elements).send()
```

---

## FastAPI Backend Template

For POCs where the frontend is separate or client-owned:

```python
# agents/ux-interface/api.py
from fastapi import FastAPI, HTTPException
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
import json
from agents.orchestrator.pipeline import run_pipeline, run_pipeline_streaming

app = FastAPI(title="[Client Name] AI API", version="1.0.0")

class QueryRequest(BaseModel):
    question: str
    session_id: str
    filters: dict = {}

class QueryResponse(BaseModel):
    answer: str
    citations: list
    intent: str

@app.post("/query", response_model=QueryResponse)
async def query(request: QueryRequest):
    try:
        result = await run_pipeline(request.question, request.session_id)
        return QueryResponse(**result)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/query/stream")
async def query_stream(request: QueryRequest):
    async def event_generator():
        async for chunk in run_pipeline_streaming(request.question, request.session_id):
            yield f"data: {json.dumps(chunk)}\n\n"
        yield "data: [DONE]\n\n"

    return StreamingResponse(event_generator(), media_type="text/event-stream")

@app.get("/health")
async def health():
    return {"status": "healthy", "version": "1.0.0"}
```

---

## UX Patterns for AI Applications

### Streaming is Required
Any response that takes > 2 seconds must stream. Static "loading..." spinners kill demos.

### Show Your Work
Always display citations/sources. It builds trust and proves the AI isn't hallucinating.

### Error Messages Must Be Human-Readable
```python
# Bad — shows internal error to user
"Error: HTTPStatusError 503 Service Unavailable"

# Good — shows actionable message
"I'm having trouble connecting to the knowledge base right now. Please try again in a moment."
```

### Session Persistence
- Demo: in-memory session state is fine
- POC: use Redis or database-backed sessions for reliability

---

## Key Risks and Mitigations

| Risk | Mitigation |
|------|-----------|
| Slow response kills demo energy | Always stream; add "typing" indicators |
| Error messages confuse non-technical audience | Catch all errors; show friendly fallback message |
| App crashes during live demo | Test with 10 consecutive queries before demo; have backup screenshots |
| Client's network blocks Azure endpoints | Test on client's network 24h before demo; have hotspot backup |
| Interface looks unpolished | Add client logo, color scheme; 30 minutes of styling pays dividends |

---

## Checklist — Layer Complete

- [ ] Interface type chosen and justified (Streamlit / Chainlit / FastAPI)
- [ ] Streaming implemented — no static loading spinners
- [ ] Citations/sources displayed in the UI
- [ ] Error states handled with user-friendly messages
- [ ] Tested with 10 consecutive queries without crash
- [ ] Client branding applied (logo, colors) for demo build
- [ ] Health endpoint implemented for POC deployments
