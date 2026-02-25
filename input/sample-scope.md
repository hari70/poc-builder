# Project Scope Specification
## Project: Contoso HR Policy Intelligence Assistant

---

### Scope Level: PROOF OF CONCEPT (POC)

---

### What This Means for the Build

This is a POC — not just a demo slide deck. The deliverable is working, 
deployable code that Contoso's IT team can review and extend. It should 
demonstrate production-readiness patterns even if not yet production-hardened.

---

### Depth Expectations by Layer

| Layer               | Demo/Prototype | This POC (Required)                        |
|--------------------|----------------|--------------------------------------------|
| Data ingestion     | Manual upload  | Automated SharePoint connector             |
| AI/RAG pipeline    | Basic Q&A      | RAG with citations + confidence scoring    |
| Application        | Single script  | Azure Functions API + proper routing       |
| UI                 | Static HTML    | React app with auth, chat history          |
| Infrastructure     | None           | Bicep templates for full Azure deployment  |
| Security           | None           | Entra ID SSO + Key Vault for all secrets   |
| Monitoring         | None           | App Insights + HR admin analytics dashboard|

---

### Agent Team Size: 7-8 Agents (Full POC depth)

### Timeline Expectation: 2-3 iteration cycles with customer

---

### Azure Services Approved for Use

- Azure OpenAI Service (GPT-5 deployment: "gpt-5-contoso")
- Azure AI Search (vector search for RAG)
- Azure Blob Storage (document staging)
- Azure Functions (Python, v2 programming model)
- Azure Static Web Apps (React frontend)
- Azure Entra ID (authentication)
- Azure Key Vault (secrets management)
- Azure Application Insights (monitoring)
- Azure Communication Services (email escalation)
- Microsoft Graph API (SharePoint document ingestion)

---

### Non-Negotiable Requirements for POC Acceptance

1. Employees can log in with Microsoft SSO — no separate login
2. Every chatbot answer shows which document + page it came from
3. If the system doesn't know, it says so and offers to escalate to HR
4. HR admin can see a dashboard of top questions this week
5. All infrastructure deployable via a single `azd up` command
6. A README that a developer can follow to deploy from scratch in under 1 hour

---

### Coding Standards for This POC

- Python 3.11 for all Azure Functions
- Semantic Kernel SDK for RAG orchestration
- React 18 + TypeScript for frontend
- Bicep for all Azure infrastructure (no ARM JSON, no Terraform)
- All secrets via Azure Key Vault — zero hardcoded credentials
- Unit tests for RAG pipeline (minimum 70% coverage)

---

### Definition of Done

The POC is complete when:
- [ ] A Contoso employee can log in, ask a policy question, and get a cited answer
- [ ] An unanswerable question triggers an HR escalation email
- [ ] HR admin dashboard shows question analytics
- [ ] All infrastructure deploys cleanly from Bicep templates
- [ ] claude doctor passes on a clean machine after following the README

