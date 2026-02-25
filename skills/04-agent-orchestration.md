# Skill: Agent Orchestration Layer
# AI Engineering Layer 4 of 7

## Purpose

The Agent Orchestration layer is the brain of the system. It decides which agents to
invoke, in what order, with what inputs, and how to merge their outputs into a coherent
result. This layer owns the Semantic Kernel pipeline, multi-agent coordination patterns,
and the conversation memory contract.

This is where complexity compounds. Keep orchestration logic explicit and testable.
A single agent doing many things is a bug masquerading as a feature.

---

## Azure Services

| Service | Role | When to Use |
|---------|------|-------------|
| **Azure OpenAI GPT-4o** | Reasoning engine for all agents | Always |
| **Azure Container Apps** | Host long-running orchestration services | POC and above |
| **Azure Service Bus** | Async message passing between agents | When agents are decoupled microservices |
| **Azure Durable Functions** | Stateful multi-step orchestration workflows | Complex branching workflows in POC |
| **Azure Cache for Redis** | Conversation history and session state | Multi-turn chat requiring memory |
| **Azure AI Foundry** | Agent evaluation, prompt flow tracing | Quality measurement |

---

## Orchestration Topology Patterns

### Pattern 1 — Sequential Pipeline
Each agent's output feeds the next agent's input. Simple, predictable, debuggable.

```
User Query → [Classifier Agent] → [Retriever Agent] → [Answerer Agent] → Response
```

**Best for:** Linear workflows, document Q&A, step-by-step processes.

```python
# agents/orchestrator/pipeline.py
import asyncio
from agents.classifier.agent import ClassifierAgent
from agents.retriever.agent import RetrieverAgent
from agents.answerer.agent import AnswererAgent

async def run_pipeline(user_query: str, session_id: str) -> dict:
    # Step 1: Classify intent
    intent = await ClassifierAgent().classify(user_query)

    # Step 2: Retrieve relevant context
    context, citations = await RetrieverAgent().retrieve(
        query=user_query,
        intent=intent,
    )

    # Step 3: Generate grounded answer
    answer = await AnswererAgent().answer(
        question=user_query,
        context=context,
        citations=citations,
    )

    return {"answer": answer, "citations": citations, "intent": intent}
```

### Pattern 2 — Parallel Fan-Out / Fan-In
Multiple agents run simultaneously; results merged by a coordinator.

```
                 ┌→ [Research Agent 1] ─┐
User Query → ───┼→ [Research Agent 2] ─┼→ [Synthesizer Agent] → Response
                 └→ [Research Agent 3] ─┘
```

**Best for:** Multi-source research, competitive analysis, report generation.

```python
async def run_parallel(query: str) -> str:
    tasks = [
        agent_1.research(query),
        agent_2.research(query),
        agent_3.research(query),
    ]
    results = await asyncio.gather(*tasks, return_exceptions=True)

    # Filter out failures; log them
    valid_results = [r for r in results if not isinstance(r, Exception)]
    return await synthesizer.merge(query, valid_results)
```

### Pattern 3 — Supervisor / Worker (Hierarchical)
A supervisor agent breaks down the task and delegates to specialist workers.

```
User Request → [Supervisor Agent]
                    ├→ delegate to [Data Analyst Agent]
                    ├→ delegate to [Writer Agent]
                    └→ aggregate results → Final Response
```

**Best for:** Complex multi-step tasks where subtask decomposition is dynamic.

```python
# agents/supervisor/agent.py using Semantic Kernel Process Framework
from semantic_kernel.processes.local_runtime.local_kernel_process import KernelProcess

# Define the process flow using SK Process Framework
# Steps: planning → parallel execution → synthesis → review
```

### Pattern 4 — Handoff (Swarm-style)
Agent A determines it should hand control to Agent B mid-conversation.

**Best for:** Customer service routing, triage workflows.
**Warning:** Hard to debug. Use Sequential or Supervisor first; escalate to Handoff
only when PRD explicitly requires dynamic routing.

---

## Semantic Kernel Agent Definition Template

```python
# agents/[agent-name]/agent.py
import os
from semantic_kernel import Kernel
from semantic_kernel.agents import ChatCompletionAgent
from semantic_kernel.connectors.ai.open_ai import AzureChatCompletion
from pathlib import Path

class [AgentName]Agent:
    """
    One-line description of what this agent does.

    Inputs:  [describe what it receives]
    Outputs: [describe what it returns]
    """

    SYSTEM_PROMPT = Path(__file__).parent / "prompts" / "system.txt"

    def __init__(self):
        self.kernel = Kernel()
        self.kernel.add_service(
            AzureChatCompletion(
                service_id="gpt4o",
                deployment_name=os.getenv("AOAI_DEPLOYMENT"),
                endpoint=os.getenv("AOAI_ENDPOINT"),
                api_key=os.getenv("AOAI_API_KEY"),
            )
        )
        self.agent = ChatCompletionAgent(
            kernel=self.kernel,
            name="[AgentName]",
            instructions=self.SYSTEM_PROMPT.read_text(),
        )

    async def run(self, input_data: dict) -> dict:
        """Main entry point. Always accepts dict, returns dict."""
        from semantic_kernel.contents import ChatHistory

        history = ChatHistory()
        history.add_user_message(str(input_data))

        response = await self.agent.get_response(history=history)
        return {"output": str(response), "agent": "[AgentName]"}
```

---

## Conversation Memory Pattern

For multi-turn conversations, maintain history in Redis or in-memory:

```python
# agents/shared/conversation_memory.py
from semantic_kernel.contents import ChatHistory

class ConversationMemory:
    def __init__(self):
        self._sessions: dict[str, ChatHistory] = {}

    def get_or_create(self, session_id: str) -> ChatHistory:
        if session_id not in self._sessions:
            self._sessions[session_id] = ChatHistory()
        return self._sessions[session_id]

    def add_exchange(self, session_id: str, user_msg: str, assistant_msg: str):
        history = self.get_or_create(session_id)
        history.add_user_message(user_msg)
        history.add_assistant_message(assistant_msg)

    def clear(self, session_id: str):
        self._sessions.pop(session_id, None)
```

For POC: replace in-memory dict with Azure Cache for Redis using `redis-py`.

---

## Intent Classification Pattern

When one orchestrator serves multiple query types, classify intent first:

```python
# prompts/classifier/system.txt
You classify user queries into exactly one of these categories:
- DOCUMENT_QA: question about specific documents or content
- PROCESS_GUIDE: how-to or procedural question
- DATA_LOOKUP: request for specific data, numbers, or facts
- GENERAL_CHAT: greeting, thanks, or off-topic

Respond with ONLY the category name, nothing else.
```

---

## Streaming Output Pattern

For any user-facing interaction, implement streaming:

```python
async def stream_response(query: str, context: str):
    """Stream tokens as they arrive — critical for UX feel."""
    async for chunk in agent.invoke_stream(query):
        yield str(chunk)
```

Always stream when expected response length > 200 tokens.

---

## Key Risks and Mitigations

| Risk | Mitigation |
|------|-----------|
| Agent loops / infinite recursion | Set max_iterations=10 on all agents; add circuit breaker |
| Latency stacking in sequential pipeline | Add timeout per agent (10s default); fail fast |
| Lost context across agent handoffs | Pass full context dict at every hop; log at each step |
| Inconsistent output format between agents | Define Pydantic schemas for agent I/O; validate at boundaries |
| Parallel agents returning contradictory answers | Synthesizer agent must reconcile explicitly; never silently drop conflicts |

---

## Checklist — Layer Complete

- [ ] Orchestration topology chosen and documented in project README
- [ ] Each agent has its own folder, `agent.py`, and `prompts/system.txt`
- [ ] All agents accept `dict` and return `dict` (consistent I/O contract)
- [ ] Streaming implemented for user-facing outputs
- [ ] Conversation memory implemented for multi-turn scenarios
- [ ] Max iterations and timeout set on all agent invocations
- [ ] Intent classifier present if orchestrator serves multiple query types
