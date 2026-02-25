# Vendor Selection Intelligence Platform — Project Specification

**Version:** 1.0  
**Status:** Active  
**Last Updated:** 2026-02-24  
**Audience:** Engineering, Design, Stakeholders

---

## 1. Project Overview

### 1.1 Problem Statement

A large U.S. homebuilder's purchasing managers currently select trade vendors (plumbing, roofing, framing, etc.) using personal relationships or lowest quoted cost. This approach ignores meaningful performance signals and is a source of avoidable project cost overruns and delays.

### 1.2 Objective

Build a **Proof of Concept (PoC)** vendor decision-support tool that gives purchasing managers a structured, data-driven view of vendor performance across three dimensions — **cost**, **capacity/availability**, and **quality** — and surfaces a ranked, explainable recommendation for vendor selection.

### 1.3 Scope Constraints

- No additional discovery sessions with the client are available.
- Real data may arrive in limited exports at a future date; the PoC runs on synthetic data until then.
- The platform must be built on **Microsoft Fabric**.
- The demo is scoped to **one division/region** and **one trade at a time**.
- Nothing built needs to be production-ready; this is an "art of the possible" demonstration.

### 1.4 Success Criteria

The PoC is successful if a purchasing manager, presented with the demo, can:
1. Select a trade and see vendors ranked by cost, capacity, and quality separately.
2. Understand *why* each vendor is ranked where it is.
3. See a clear top-3 recommendation.
4. (Stretch) Upload a handwritten note about a vendor and see that signal reflected in capacity rankings.

---

## 2. User Story

> *"I am a purchasing manager looking at vendor options for plumbing. I want to see which vendors are available for an upcoming build and how they rank in terms of cost, capacity, and quality. I want to understand why some vendors are ranked higher than others in each area. Ideally, I can upload a photo of my handwritten notes on a vendor's availability and see how that affects their capacity ranking."*

**Persona:** Purchasing Manager  
**Division:** Single demo region  
**Trade in demo:** Plumbing (stand-in for any trade)

---

## 3. Architecture Overview

### 3.1 Guiding Principle: Synthetic Gold First

Because real data is not yet available, the Gold layer (metrics and scorecards) is built first using synthetic data. This allows API and front-end development to proceed in parallel. When real data arrives, a Bronze → Silver pipeline will be built underneath, but the Gold schema will remain unchanged.

```
[Synthetic Data Generator]
         |
         ▼
   [Gold Layer] ──── Vendor Scorecards, Rankings, Explanations
         |
         ▼
     [REST API] ──── FastAPI, Swagger docs
         |
         ▼
  [Front-End Demo] ── React, single region/trade view
```

Future state (real data path):

```
[Source Systems: ERP, POs, Warranty, Notes]
         |
         ▼
  [Bronze Layer] ──── Raw ingestion in OneLake
         |
         ▼
  [Silver Layer] ──── Cleaned, joined, schema-enforced
         |
         ▼
   [Gold Layer] ──── Same schema as synthetic Gold
```

### 3.2 Infrastructure

| Component | Technology |
|---|---|
| Data Platform | Microsoft Fabric (OneLake + Lakehouse) |
| Compute | Fabric Notebooks (PySpark / Python) |
| Gold Storage | Fabric Lakehouse Delta tables |
| API | FastAPI (local first, then Azure Container Apps or Azure Functions) |
| API Docs | Swagger / OpenAPI auto-generated via FastAPI |
| Front-End | React (single-page app) |
| LLM / Vision (NLP feature) | Azure OpenAI (GPT-4o with vision) via Fabric or direct API call |

---

## 4. Data Model

### 4.1 Core Entities

**Vendor**
- `vendor_id` (PK)
- `vendor_name`
- `trade` — one trade per vendor for this PoC (e.g., Plumbing, Roofing, Framing)
- `region`
- `is_active` (boolean)

**Plan**
- `plan_id` (PK)
- `plan_name` (e.g., "Plan A", "Plan B")
- `plan_description`

**Lot**
- `lot_id` (PK)
- `plan_id` (FK → Plan)
- `region`
- `division`

**Cost Code**
- `cost_code_id` (PK)
- `trade`
- `description`
- `plan_id` (FK — each cost code scoped to a plan)
- `budgeted_amount` — the estimated/expected cost for this code on this plan

**Purchase Order (PO)**
- `po_id` (PK)
- `vendor_id` (FK → Vendor)
- `lot_id` (FK → Lot)
- `cost_code_id` (FK → Cost Code)
- `plan_id` (FK — denormalized for query convenience)
- `actual_amount` — what was invoiced/paid
- `budgeted_amount` — copied from Cost Code at time of PO creation
- `start_date` — inferred work start (from PO issue date)
- `end_date` — inferred work completion (from PO close/payment date)
- `cycle_time_days` — derived: `end_date - start_date`

> **Known Assumption:** PO start/end dates are used as proxies for actual on-site work start and completion. In real ERP data (e.g., Hyphen Solutions, BuildPro), POs may be cut after work completes. This assumption is documented and should be validated when real data arrives.

**Warranty Claim**
- `claim_id` (PK)
- `vendor_id` (FK → Vendor)
- `lot_id` (FK → Lot)
- `plan_id` (FK — denormalized)
- `claim_date`
- `claim_value_usd`
- `claim_description`

**Availability Note** (unstructured source → structured output)
- `note_id` (PK)
- `vendor_id` (FK → Vendor)
- `note_date`
- `raw_content` — original text or reference to image file
- `input_type` — `text` | `image`
- `extracted_signal` — `positive` | `negative` | `neutral`
- `availability_summary` — short natural language extraction (e.g., "Vendor unavailable until mid-March due to crew shortage")
- `affects_capacity` (boolean) — whether this note should factor into capacity ranking
- `processed_by` — `azure_openai_vision` | `manual`
- `processed_at` (timestamp)

### 4.2 Synthetic Data Parameters

| Entity | Target Volume |
|---|---|
| Trades | 3 (Plumbing, Roofing, Framing) |
| Vendors per trade | 8–10 |
| Plan types | 6 |
| Lots | ~150–200 |
| Months of PO history | 24 months |
| Warranty claims | ~80–120 total |
| Availability notes | 10–20 (for demo of NLP feature) |

### 4.3 Embedded Vendor Stories (Synthetic Data)

The synthetic data must encode the following archetypes to make the demo narrative compelling. These are the stories the purchasing manager should "discover":

| Vendor Archetype | Cost | Capacity | Quality | Story |
|---|---|---|---|---|
| The Safe Bet | On budget | Fast, consistent | Low claims | Clearly the best overall choice |
| The Cheap Risk | Under budget | Slow, inconsistent | High claim rate | Tempting on cost, hidden downstream cost |
| The Reliable Workhorse | Slightly over | Fast, very consistent | Low claims | Good value when quality matters |
| The New Vendor | On budget | Limited history | No claims yet | Unknown — flags that data is thin |
| The Declining Vendor | Trending over budget | Getting slower | Claims increasing recently | Was good 18 months ago, degrading now |
| The Unavailable Vendor | On budget | Fast historically | Low claims | Has an availability note flagging near-term unavailability |

---

## 5. Gold Layer — Metric Definitions

All Gold tables live in the Fabric Lakehouse and are materialized Delta tables refreshed on a schedule. There are two sub-layers: **Analytical Gold** (used by scoring logic) and **Serving Gold** (pre-aggregated, consumed directly by the API).

### 5.1 Cost Metrics (per vendor, per plan type)

Scoped to: vendors who have completed POs for the specific plan type being queried.

| Metric | Definition |
|---|---|
| `avg_actual_cost` | Mean of `actual_amount` across all POs for vendor × plan |
| `avg_budgeted_cost` | Mean of `budgeted_amount` across same POs |
| `budget_variance_pct` | `(avg_actual_cost - avg_budgeted_cost) / avg_budgeted_cost × 100` |
| `on_or_under_budget_rate` | % of POs where `actual_amount <= budgeted_amount` (binary per PO, aggregated) |
| `po_count` | Number of completed POs — used to flag thin data |

**Cost Score (0–100):** Derived from `on_or_under_budget_rate` and `budget_variance_pct`. Vendors who consistently come in on/under budget score higher. Absolute cost level is surfaced as a separate data point, not factored into the rank score (to avoid penalizing vendors who take on harder builds).

### 5.2 Capacity Metrics (per vendor, per plan type)

| Metric | Definition |
|---|---|
| `avg_cycle_time_days` | Mean of `cycle_time_days` across all POs for vendor × plan |
| `stddev_cycle_time_days` | Standard deviation — measures consistency |
| `cycle_time_pct_rank` | Percentile rank vs. other vendors for this plan (lower is faster) |
| `has_disqualifying_note` | Boolean — true if any recent availability note signals unavailability in the target window |
| `note_signal` | Latest `extracted_signal` from availability notes: `positive` | `negative` | `neutral` | `none` |
| `note_summary` | Plain-language summary from most recent note |

**Capacity Score (0–100):** Primary signal is `avg_cycle_time_days` (normalized). Secondary signal is `stddev_cycle_time_days` (lower variance = better). **Hard cutoff:** If `has_disqualifying_note = true`, the vendor is filtered from the available pool before ranking. The note does not adjust the score — it gates inclusion entirely. This keeps scoring logic simple and prevents availability notes from being partially offset by a good historical score.

### 5.3 Quality Metrics (per vendor — not per plan type, to reduce bias)

| Metric | Definition |
|---|---|
| `total_claim_count` | Total warranty claims ever filed against vendor |
| `claim_rate` | Claims per completed PO (`total_claim_count / po_count`) |
| `total_claim_value_usd` | Total dollar value of all claims |
| `avg_claim_value_usd` | Mean claim value |
| `lots_with_claims` | Count of distinct lots that generated a claim |

**Quality Score (0–100):** Lower is better for all three metrics. Score is a weighted combination of `claim_rate` (primary) and `total_claim_value_usd` normalized by work volume (secondary). `claim_count` is surfaced as context but not double-counted in scoring.

### 5.4 Composite Vendor Scorecard (Serving Gold)

One row per vendor per trade per plan type. This is the primary table consumed by the API.

| Column | Description |
|---|---|
| `vendor_id` | |
| `vendor_name` | |
| `trade` | |
| `plan_id` / `plan_name` | |
| `region` | |
| `cost_score` | 0–100 |
| `capacity_score` | 0–100 |
| `quality_score` | 0–100 |
| `composite_score` | Weighted sum (see weights below) |
| `cost_rank` | Rank among eligible vendors by cost_score |
| `capacity_rank` | Rank among eligible vendors by capacity_score |
| `quality_rank` | Rank among eligible vendors by quality_score |
| `composite_rank` | Rank by composite_score |
| `is_eligible` | False if disqualified by availability note |
| `cost_explanation` | Plain-language string (generated) |
| `capacity_explanation` | Plain-language string (generated) |
| `quality_explanation` | Plain-language string (generated) |
| `composite_explanation` | Summary explanation for overall rank |
| `data_confidence` | `high` | `medium` | `low` — based on `po_count` |

**Default Composite Weights (v1.0):**

| Dimension | Weight |
|---|---|
| Cost | 40% |
| Capacity | 35% |
| Quality | 25% |

> These weights are a starting point. The intended future state is to train a regression model on real data with total project cost as the target variable to derive empirically optimal weights.

**Explanation Generation:** Explanations are template-driven strings populated from metric values. Examples:
- Cost: *"Ranked #1 on cost. Stays on or under budget 87% of the time across 14 Plan A builds. Average actual cost is 4% below budget."*
- Capacity: *"Ranked #3 on capacity. Completes Plan A in an average of 6.2 days (vs. trade average of 5.8 days). High consistency — low variance in cycle time."*
- Quality: *"Ranked #2 on quality. 1 warranty claim across 14 builds (0.07 claim rate), totaling $320."*

---

## 6. Unstructured Notes Pipeline (NLP Feature)

This feature is scoped as a **demo showcase** — it does not need to be a persistent or production-ready pipeline.

### 6.1 Flow

1. User uploads a photo of a handwritten availability note via the front-end.
2. Front-end sends image (base64) to the API endpoint `POST /notes/process`.
3. API calls **Azure OpenAI GPT-4o** (vision) with the image and a structured extraction prompt.
4. Model returns a JSON payload conforming to the Availability Note schema (see Section 4.1).
5. API writes the extracted note to the `availability_notes` Gold table.
6. API triggers a re-score for the affected vendor (or returns a recalculated scorecard inline).
7. Front-end re-renders the capacity ranking to reflect the note.

### 6.2 Extraction Prompt Design (Draft)

```
You are a data extraction assistant for a homebuilder's vendor management system.
You will be shown a photo of a handwritten note about a trade vendor's availability.

Extract the following fields and return ONLY valid JSON with no other text:
{
  "vendor_name_mentioned": "<string or null>",
  "availability_signal": "<positive|negative|neutral>",
  "affects_capacity": <true|false>,
  "has_disqualifying_unavailability": <true|false>,
  "availability_summary": "<1-2 sentence plain English summary of what the note says about availability>",
  "date_range_mentioned": "<string describing any date range mentioned, or null>"
}

If the note is illegible or contains no availability information, return:
{ "availability_signal": "neutral", "affects_capacity": false, "has_disqualifying_unavailability": false, "availability_summary": "Note did not contain interpretable availability information." }
```

### 6.3 How the Note Affects Ranking

- If `has_disqualifying_unavailability = true`: vendor is removed from eligible pool (`is_eligible = false`). This is a hard filter, not a score penalty.
- If `availability_signal = negative` but not disqualifying: noted in the `note_signal` field and surfaced in the capacity explanation. No score adjustment for PoC simplicity.
- If `availability_signal = positive`: noted in explanation as confirmatory signal.

---

## 7. API Specification

### 7.1 Overview

A **FastAPI** application exposing RESTful endpoints. Swagger UI auto-generated at `/docs`. The purpose is to demonstrate that any downstream purchasing application could consume this data — not to be a production-ready integration.

**Base URL (local):** `http://localhost:8000`  
**Base URL (deployed):** TBD (Azure Container Apps or Azure Functions)

### 7.2 Endpoints

#### `GET /vendors`
Returns all vendors, optionally filtered by trade and region.

**Query params:** `trade`, `region`, `plan_id`  
**Response:** Array of vendor objects with metadata.

---

#### `GET /vendors/{vendor_id}/scorecard`
Returns the full scorecard for a single vendor for a given plan type.

**Query params:** `plan_id` (required)  
**Response:** Full scorecard row from Serving Gold (all metrics, scores, explanations).

---

#### `GET /rankings`
Returns ranked vendor list for a given trade, plan, and region. Core endpoint for the front-end.

**Query params:** `trade` (required), `plan_id` (required), `region` (required)  
**Response:**
```json
{
  "trade": "Plumbing",
  "plan_id": "plan_a",
  "region": "Southwest",
  "eligible_vendor_count": 7,
  "rankings": {
    "cost": [ { "rank": 1, "vendor_id": "...", "vendor_name": "...", "cost_score": 91, "explanation": "..." }, ... ],
    "capacity": [ ... ],
    "quality": [ ... ],
    "composite": [ ... ]
  },
  "top_3_recommendation": [
    { "rank": 1, "vendor_id": "...", "vendor_name": "...", "composite_score": 88, "explanation": "..." },
    ...
  ]
}
```

---

#### `POST /notes/process`
Accepts an image of a handwritten note, extracts structured availability data, updates the vendor's note record, and returns an updated scorecard/ranking.

**Request body:**
```json
{
  "vendor_id": "string",
  "image_base64": "string",
  "note_date": "YYYY-MM-DD"
}
```
**Response:** Extracted note object + updated capacity score and rank for affected vendor.

---

#### `GET /plans`
Returns list of available plan types with ids and names.

---

#### `GET /trades`
Returns list of available trades.

---

### 7.3 API Documentation

FastAPI auto-generates OpenAPI 3.0 spec at `/openapi.json` and interactive Swagger UI at `/docs`. This serves as the Swagger contract demonstrable to the client's dev team.

---

## 8. Front-End Specification

### 8.1 Overview

A single-page React application. Scoped to one region. Demo flow walks through one purchasing decision from trade selection to vendor recommendation.

### 8.2 Pages / Views

**View 1 — Trade & Plan Selector**
- Dropdowns: Select Trade, Select Plan Type
- On selection: fetches `/rankings` and navigates to View 2

**View 2 — Vendor Rankings Dashboard** (main view)

Layout: Three ranked lists side by side + a top-3 recommendation panel.

*Cost Ranking Panel*
- Ordered list of eligible vendors by cost score
- Each row shows: Vendor Name, Cost Score, Budget Variance %, On-Budget Rate
- Expandable "Why?" section showing `cost_explanation`

*Capacity Ranking Panel*
- Ordered list by capacity score
- Each row shows: Vendor Name, Capacity Score, Avg Cycle Time, Consistency (low/med/high)
- Vendors with disqualifying availability notes shown as greyed out with a badge: "Flagged Unavailable"
- Note summary shown inline for flagged vendors
- Expandable "Why?" section showing `capacity_explanation`

*Quality Ranking Panel*
- Ordered list by quality score
- Each row shows: Vendor Name, Quality Score, Claim Rate, Total Claim Value
- Expandable "Why?" section showing `quality_explanation`

*Top 3 Recommendation Panel*
- Cards for #1, #2, #3 composite-ranked vendors
- Each card: Vendor Name, Composite Score, Mini bar chart showing cost/capacity/quality breakdown
- Composite explanation text

**View 3 — Note Upload (Stretch Feature)**
- File upload component (accepts image: jpg, png, heic)
- Vendor selector (which vendor does this note pertain to?)
- On upload: loading state → calls `POST /notes/process` → shows extracted note summary
- Shows before/after capacity rank change for affected vendor
- Confirmation message: "Note processed — [Vendor X] has been flagged as unavailable and removed from rankings"

### 8.3 UI/UX Principles

- The tool is a **decision support aid**, not a decision replacement. Rankings are shown with explanations. No recommendation is surfaced without context.
- Vendors with thin data (`data_confidence = low`) are flagged with a visual indicator ("Limited history — interpret with caution").
- The composite recommendation is shown, but the three individual ranked lists are equally prominent so purchasing managers can weight dimensions themselves.

---

## 9. Development Phases

### Phase 1 — Foundation (Synthetic Data + Gold Layer)
- [ ] Design and finalize entity schemas
- [ ] Build synthetic data generator (Python) with embedded vendor story archetypes
- [ ] Create Gold Delta tables in Fabric Lakehouse
- [ ] Build metric calculation notebooks (cost, capacity, quality scores)
- [ ] Build Serving Gold scorecard table with explanations
- [ ] Validate synthetic stories surface correctly in scorecard output

### Phase 2 — API
- [ ] Scaffold FastAPI app
- [ ] Implement `/rankings`, `/vendors`, `/plans`, `/trades` endpoints
- [ ] Connect to Fabric Lakehouse via SQL analytics endpoint or Fabric SDK
- [ ] Generate and validate Swagger docs
- [ ] Local testing

### Phase 3 — Front-End
- [ ] Scaffold React app
- [ ] Implement Trade/Plan selector
- [ ] Implement three-panel rankings view with expandable explanations
- [ ] Implement Top 3 recommendation panel
- [ ] Connect to API
- [ ] End-to-end demo flow testing

### Phase 4 — NLP Notes Feature (Stretch)
- [ ] Implement `POST /notes/process` endpoint
- [ ] Build Azure OpenAI vision extraction call with schema enforcement
- [ ] Update Gold layer logic to handle note ingestion
- [ ] Implement note upload UI in front-end
- [ ] Test with synthetic handwritten note images

### Phase 5 — Future (Post-PoC)
- [ ] Bronze ingestion layer for real ERP data
- [ ] Silver cleaning and transformation layer
- [ ] Recency weighting on cost and capacity metrics (in collaboration with business)
- [ ] Composite weight optimization model (regression on total project cost)
- [ ] Multi-region support
- [ ] Persistent note accumulation and audit trail

---

## 10. Open Decisions & Assumptions Log

| # | Topic | Decision / Assumption | Status |
|---|---|---|---|
| 1 | PO date proxy | Start/end dates on POs are used as proxies for actual work duration. May not reflect true on-site dates in real ERP. | Assumed — validate on real data |
| 2 | Composite weights | 40/35/25 cost/capacity/quality default. Will be revisited with real data + model. | Decided for PoC |
| 3 | Quality scope | Warranty metrics at vendor level only (not plan level) to reduce attribution bias. | Decided |
| 4 | Availability note effect | Disqualifying notes hard-filter vendors out of rankings. Non-disqualifying notes are surfaced but don't adjust score. | Decided for PoC |
| 5 | One vendor, one trade | Each vendor is assigned a single trade in the data model for PoC simplicity. | Decided |
| 6 | Vendor filtering by plan | Rankings only include vendors who have prior PO history for the selected plan type. | Decided |
| 7 | Vendor count per trade | 8–10 vendors per trade in synthetic data. | Decided |
| 8 | Note persistence | Notes are demo-only. No persistent storage or audit trail required for PoC. | Decided |
| 9 | Region scope | Demo is locked to one region. Multi-region is post-PoC. | Decided |
| 10 | Recency weighting | Not implemented in PoC. Flagged as future work requiring business input. | Deferred |

---

## 11. Glossary

| Term | Definition |
|---|---|
| Plan | A standardized house design/blueprint (e.g., Plan A). Lots are assigned a plan. |
| Lot | A specific parcel of land being developed. Each lot has one plan. |
| Cost Code | A line-item category of work within a trade for a given plan (e.g., rough plumbing for Plan A). |
| PO (Purchase Order) | The transactional record of work contracted to a vendor for a specific lot and cost code. |
| Trade | A category of construction work performed by a specialist vendor (e.g., Plumbing, Roofing). |
| Cycle Time | The number of days between PO start and PO end — used as a proxy for how long a vendor takes to complete work. |
| Budget Variance | The percentage difference between actual PO cost and the budgeted cost code amount. |
| Claim Rate | Number of warranty claims divided by number of completed POs for a vendor. |
| Gold Layer | The metric and scorecard layer in the data architecture. Pre-aggregated, optimized for API consumption. |
| Serving Gold | A sub-layer of Gold containing pre-joined, API-ready vendor scorecards. |
| Disqualifying Note | An availability note that signals a vendor cannot take work in the relevant time window. Causes hard exclusion from rankings. |
