# Project Requirements Definition (PRD)
## Project: Contoso HR Policy Intelligence Assistant

---

### 1. Business Problem

Contoso Corporation has 8,000 employees across 12 countries. Their HR team receives
over 400 repetitive questions per week about company policies — leave entitlements,
expense limits, remote work rules, and benefits. HR staff spend ~30% of their time
answering questions already documented in policy PDFs that employees can't easily search.

**Core ask:** An AI assistant that lets employees ask natural language questions and
get accurate, cited answers from official HR policy documents — available 24/7,
reducing HR workload by at least 40%.

---

### 2. Objectives

- Allow employees to ask questions in plain English about HR policies
- Return accurate answers grounded only in official Contoso policy documents
- Show the source document and page number for every answer (citations)
- Escalate unanswerable questions to an HR representative via email
- Track most common questions for HR team analytics

---

### 3. Users

| User Type       | Description                              | Volume       |
|----------------|------------------------------------------|--------------|
| Employee        | Any Contoso staff asking HR questions    | 8,000 users  |
| HR Admin        | Reviews escalations and analytics        | 12 users     |

---

### 4. Data Sources

- 47 HR policy PDF documents (avg 12 pages each), stored in SharePoint today
- New policies published ~monthly by HR team
- Documents are in English only (v1 scope)

---

### 5. Required AI Capabilities

- **RAG (Retrieval Augmented Generation):** Ground all answers in policy documents
- **Citation extraction:** Every answer must reference source doc + page
- **Confidence scoring:** If confidence is low, escalate to HR instead of guessing
- **Semantic search:** Find relevant policies even when employee uses different words

---

### 6. User Experience Requirements

- Simple chat interface — employees should need zero training
- Works on desktop browser (mobile-responsive is nice-to-have)
- Response time under 5 seconds
- HR Admin dashboard showing: top questions, escalation rate, weekly usage trends

---

### 7. Integration Requirements

- Ingest documents from SharePoint Online (read-only)
- Send escalation emails via Microsoft 365 / Outlook
- SSO via Microsoft Entra ID (employees log in with their corporate account)

---

### 8. Security & Compliance

- All data stays within Contoso's Azure tenant (no data leaves Azure boundary)
- PII must not be stored in chat logs
- Only authenticated Contoso employees can access the chatbot
- Document access follows existing SharePoint permissions

---

### 9. Success Metrics

- 40% reduction in repetitive HR tickets within 60 days of launch
- Answer accuracy > 90% (validated by HR team spot-checks)
- Employee satisfaction score > 4/5 in post-interaction survey
- Average response time < 5 seconds

---

### 10. Out of Scope (v1)

- Multilingual support
- Mobile native app
- Integration with HRIS systems (Workday, SAP)
- Writing or updating policy documents

