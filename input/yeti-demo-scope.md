# Project Scope Specification
## Project: YETI Warranty Vision Assistant — DEMO

---

### Scope Level: DEMO / PROTOTYPE

---

### Agent Team Size: 3 Agents (lightweight, fast to build)

---

### The 3 Demo Agents

| Agent                  | Responsibility                                   |
|-----------------------|--------------------------------------------------|
| Vision Agent           | Calls GPT-5 vision to analyze uploaded photo     |
| Decision Agent         | Applies warranty logic, returns recommendation   |
| UI Agent               | Builds the single-page upload + results interface|

---

### Azure Services (Minimal Set)

- Azure OpenAI GPT-5 with vision (already deployed ✅)
- Azure Static Web Apps (hosts the demo UI)
- Azure Functions (1 function — the vision + decision pipeline)

That's it. No database, no auth, no search index.

---

### Tech Stack

- Python 3.11 — Azure Function backend
- HTML + Tailwind CSS — simple single page (no React needed for demo)
- Azure OpenAI SDK — vision calls
- Local JSON file — YETI product catalog lookup

---

### Folder Structure Claude Code Should Generate

```
/output/yeti-warranty-demo/
├── CLAUDE.md                    ← agent instructions
├── README.md                    ← how to run locally in 5 minutes
├── .env.example                 ← only 2 values needed
│
├── /agents/
│   ├── vision-agent/
│   │   ├── agent.md             ← agent definition
│   │   └── vision_analyzer.py  ← calls GPT-5 vision API
│   ├── decision-agent/
│   │   ├── agent.md
│   │   └── warranty_logic.py   ← approve/deny/escalate rules
│   └── ui-agent/
│       ├── agent.md
│       └── index.html           ← upload form + results display
│
├── /api/
│   └── warranty_check/
│       └── __init__.py         ← Azure Function entry point
│
└── /data/
    ├── yeti_products.json       ← product catalog (10 products)
    └── /sample_photos/          ← test images for demo
```

---

### .env for Demo (Only 2 Values)

```
AOAI_ENDPOINT=https://<your-resource>.openai.azure.com/
AOAI_API_KEY=<your-key>
AOAI_DEPLOYMENT=gpt-5-contoso
```

---

### Definition of Done for Demo

- [ ] Upload a YETI cooler photo → AI identifies it correctly
- [ ] Upload a cracked tumbler photo → AI recommends APPROVE
- [ ] Upload a scratched bag → AI recommends ESCALATE
- [ ] Whole thing runs locally with `func start` in under 5 minutes setup
- [ ] Looks presentable enough to show YETI stakeholders

