# Project Scope Specification
## Project: YETI Warranty Intelligence Platform — FULL POC

---

### Scope Level: PROOF OF CONCEPT (POC)

---

### Agent Team Size: 8 Agents (Full POC depth — all 7 layers)

---

### The 8 POC Agents

| #  | Agent                    | Layer          | Responsibility                                      |
|----|--------------------------|----------------|-----------------------------------------------------|
| 1  | Data Agent               | Data           | Blob storage, Cosmos DB schema, product catalog     |
| 2  | Vision Agent             | AI/ML          | GPT-5 multi-image analysis, product ID, damage class|
| 3  | Decision Agent           | AI/ML          | Confidence scoring, policy reasoning, fraud signals |
| 4  | API Agent                | Application    | Azure Functions REST API, claim routing logic       |
| 5  | Integration Agent        | Integration    | Order API connector, email, fulfillment webhook     |
| 6  | Infrastructure Agent     | Infrastructure | Bicep templates, azd deployment, CI/CD pipeline     |
| 7  | Security Agent           | Security       | Entra ID, Key Vault, RBAC, audit logging, GDPR      |
| 8  | UX Agent                 | UX             | Customer portal, agent workspace, manager dashboard |

---

### Azure Services (Full Stack)

| Service                        | Used By           | Purpose                              |
|-------------------------------|-------------------|--------------------------------------|
| Azure OpenAI GPT-5 Vision      | Vision Agent      | Analyze damage photos                |
| Azure Blob Storage             | Data Agent        | Store customer photos encrypted      |
| Azure Cosmos DB                | Data Agent        | Claims, decisions, audit log         |
| Azure SQL                      | Data Agent        | Product catalog, warranty policies   |
| Azure Functions (Python)       | API Agent         | Serverless claim processing pipeline |
| Azure Static Web Apps          | UX Agent          | Host React frontend                  |
| Azure API Management           | Integration Agent | Single API gateway                   |
| Azure Communication Services   | Integration Agent | Customer email notifications         |
| Azure Entra ID                 | Security Agent    | SSO for agents and managers          |
| Azure Key Vault                | Security Agent    | All secrets, connection strings      |
| Azure Application Insights     | Infrastructure    | Monitoring, alerting, performance    |
| Azure Container Apps           | Infrastructure    | Run any long-running processes       |

---

### Tech Stack

- **Backend:** Python 3.11, Azure Functions v2
- **AI Orchestration:** Semantic Kernel (agent coordination)
- **Frontend:** React 18 + TypeScript + Tailwind CSS
- **Infrastructure:** Bicep (all resources), azd for one-command deploy
- **Database:** Cosmos DB (claims) + Azure SQL (product catalog)
- **Auth:** MSAL.js (frontend) + Entra ID app registration

---

### Folder Structure Claude Code Should Generate

```
/output/yeti-warranty-poc/
│
├── CLAUDE.md                         ← orchestration instructions
├── README.md                         ← deploy from scratch in <1 hour
├── azure.yaml                        ← azd configuration
├── .env.example                      ← all required env vars documented
│
├── /agents/
│   ├── 01-data-agent/
│   │   ├── agent.md
│   │   ├── cosmos_schema.py
│   │   ├── blob_storage.py
│   │   └── product_catalog.sql
│   ├── 02-vision-agent/
│   │   ├── agent.md
│   │   ├── vision_analyzer.py        ← GPT-5 vision calls
│   │   ├── product_identifier.py
│   │   └── damage_classifier.py
│   ├── 03-decision-agent/
│   │   ├── agent.md
│   │   ├── confidence_scorer.py
│   │   ├── policy_reasoner.py
│   │   └── fraud_detector.py
│   ├── 04-api-agent/
│   │   ├── agent.md
│   │   ├── submit_claim/             ← Azure Function
│   │   ├── get_claim_status/
│   │   └── agent_review/
│   ├── 05-integration-agent/
│   │   ├── agent.md
│   │   ├── order_verification.py
│   │   ├── email_notifications.py
│   │   └── fulfillment_webhook.py
│   ├── 06-infrastructure-agent/
│   │   ├── agent.md
│   │   └── /bicep/
│   │       ├── main.bicep
│   │       ├── storage.bicep
│   │       ├── cosmos.bicep
│   │       ├── functions.bicep
│   │       ├── staticwebapp.bicep
│   │       └── keyvault.bicep
│   ├── 07-security-agent/
│   │   ├── agent.md
│   │   ├── entra_app_registration.md
│   │   ├── rbac_assignments.bicep
│   │   └── audit_logger.py
│   └── 08-ux-agent/
│       ├── agent.md
│       └── /frontend/
│           ├── /customer-portal/     ← claim submission
│           ├── /agent-workspace/     ← escalation review queue
│           └── /manager-dashboard/  ← analytics + AI accuracy
│
├── /tests/
│   ├── test_vision_agent.py
│   ├── test_decision_agent.py
│   └── /sample_photos/              ← YETI test images
│
└── /docs/
    ├── architecture-diagram.md
    ├── api-reference.md
    └── agent-team-overview.md
```

---

### Definition of Done for POC

- [ ] Customer submits claim with 3 photos → AI analyzes and decides in < 10 sec
- [ ] High confidence claim → auto-approved, customer gets email immediately
- [ ] Low confidence claim → appears in agent queue with AI reasoning visible
- [ ] Agent approves/overrides → decision logged with agent ID and reason
- [ ] Manager dashboard shows live claim stats and AI accuracy rate
- [ ] All infrastructure deploys with single `azd up` command
- [ ] README walkthrough tested on a clean machine in under 60 minutes
- [ ] Unit tests pass for vision and decision agents (> 70% coverage)

---

### .env for POC (Full Set, Grouped by Agent)

```bash
# Vision + Decision Agents
AOAI_ENDPOINT=https://<resource>.openai.azure.com/
AOAI_DEPLOYMENT=gpt-5-contoso
AOAI_API_KEY=<from-key-vault>

# Data Agent
COSMOS_ENDPOINT=https://<resource>.documents.azure.com/
COSMOS_DB_NAME=yeti-warranty
BLOB_ACCOUNT_NAME=<storage-account>
BLOB_CONTAINER=claim-photos

# Integration Agent
ACS_CONNECTION_STRING=<azure-comms-services>
ORDER_API_ENDPOINT=https://api.yeti.com/orders
ORDER_API_KEY=<yeti-provided>

# Security Agent
ENTRA_TENANT_ID=<tenant-id>
ENTRA_CLIENT_ID=<app-registration-id>

# All above values stored in Key Vault at runtime
KEY_VAULT_URL=https://<keyvault>.vault.azure.net/
```

