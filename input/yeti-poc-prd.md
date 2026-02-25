# Project Requirements Definition (PRD)
## Project: YETI Outfitter Warranty Intelligence Platform — FULL POC

---

### 1. Business Problem

YETI's Warranty Team (called "Outfitters") manually processes hundreds of warranty
claims per week. Based on YETI's Outfitter Warranty Training, each claim requires:

1. Reviewing customer contact + purchase info
2. Verifying product model, color, and purchase source
3. Assessing photos to determine if damage is a covered defect
4. Checking the correct warranty period (5-year vs 3-year by product line)
5. Creating an RMA exchange or replacement order in the system
6. Logging case reason, resolution, and comments

This is entirely manual today. Inconsistent decisions between Outfitters,
slow turnaround, and high volume create a poor customer experience and
significant operational cost.

---

### 2. Objectives

- Automate photo-based damage assessment using computer vision
- Enforce YETI's exact warranty rules consistently across all claims
- Auto-process clear APPROVE and DENY cases (no Outfitter needed)
- Route ambiguous cases to Outfitters with full AI reasoning pre-populated
- Generate RMA/replacement order data for approved claims automatically
- Give Warranty Managers visibility into claim volume, AI accuracy, denial reasons

---

### 3. Users

| User Type          | Description                                              | Volume      |
|-------------------|----------------------------------------------------------|-------------|
| Customer           | YETI product owner submitting a warranty claim           | 800+/week   |
| Outfitter (Agent)  | YETI warranty team member reviewing escalated claims     | 25 staff    |
| Warranty Manager   | Monitors AI accuracy, team performance, claim trends     | 3 managers  |

---

### 4. YETI Warranty Rules (Source of Truth for AI)

**5-Year Warranty Product Lines:**
Tundra, Roadie, V Series, Tank, Silo, Ice, Rambler, Yonder,
LoadOut, Hondo, Trailhead Camp Chair, Boomer Dog Bowl

**3-Year Warranty Product Lines:**
Hopper, Panga, Camino, SideKick Dry, Lowlands Blanket,
Trailhead Dog Bed, Crossroads

**Not Covered — Auto-Deny Triggers:**
- Punctures (visible holes from sharp objects)
- Scratches (surface cosmetic damage)
- Normal wear and tear (fading, scuffs from regular use)

**Conditions Required for Approval:**
- Purchased from YETI.com, YETI store, or authorized dealer
- Used as intended, care instructions followed
- Product must be returned (EXCEPT: custom drinkware, APO/DPO/FPO customers)

**Note:** Warranty support may extend beyond stated period at YETI's discretion
for good customer experience — flag these for Manager review.

---

### 5. Claim Submission Requirements (Matching YETI's Current Form)

The AI system must collect and validate:
- Contact information (name, email, shipping address)
- Purchase information (date, retailer, order number if available)
- Product model and color
- Photos of the product (up to 5 images)
- Description of the defect or performance issue

---

### 6. Claim Processing Flow (Automating YETI's Current Manual Process)

```
Customer submits claim form + photos
              ↓
AI validates completeness (all required fields present?)
              ↓
GPT-5 Vision analyzes all photos
  → Identifies YETI product line + model
  → Classifies damage type
  → Checks against not-covered list
              ↓
Policy engine applies warranty rules
  → Is product in 5yr or 3yr category?
  → Is purchase source verified?
  → Does damage type qualify?
              ↓
        ┌─────┴──────┐
   Confidence        Confidence
     > 85%           50-85%
        ↓               ↓
  AUTO-DECISION    ESCALATE TO
  Approve/Deny     OUTFITTER
        ↓               ↓
  RMA generated   Outfitter sees:
  Customer email   • Photos
  sent             • AI analysis
                   • Recommended decision
                   • Policy reference
                   • One-click approve/override
```

---

### 7. Case Requirements (Matching YETI's Training Doc Fields)

Every processed claim must populate:
- Account and Contact Name
- Case Subject Line (auto-generated)
- Product of Interest (AI-identified)
- RMA Information (auto-generated on approval)
- Case Reason (AI-classified damage type)
- Case Resolution (AI decision + Outfitter override if applicable)
- Case Comments (AI reasoning in plain English)

---

### 8. User Experience Requirements

**Customer Claim Portal:**
- Submit: contact info, purchase info, product details, up to 5 photos, defect description
- Status tracker: Submitted → Under Review → Decision Made
- Email notification with clear approval/denial reason
- Mobile-responsive (YETI's customer base is active/outdoor)
- Return shipping label generation on approved claims

**Outfitter Workspace:**
- Escalated claim queue, priority-sorted
- Side-by-side: customer photos + AI damage analysis overlay
- AI recommendation with policy reference shown prominently
- One-click Approve / Deny with mandatory override reason
- RMA creation trigger on approval
- Customer purchase history panel

**Manager Dashboard:**
- Claims volume: total / auto-approved / auto-denied / escalated (daily/weekly)
- AI accuracy: Outfitter agreement rate with AI recommendation
- Top denial reasons this month (puncture vs scratch vs wear)
- Average resolution time
- Claims approaching warranty period boundary (flag for discretionary review)
- Outfitter workload distribution

---

### 9. Integration Requirements

- **YETI Order System:** Verify purchase date, retailer, product SKU
- **RMA System:** Auto-generate exchange/replacement orders on approval
- **Email (Azure Communication Services):** Customer claim status notifications
- **Microsoft Entra ID:** Outfitter and Manager SSO
- **Return Shipping API:** Generate prepaid labels for approved returns

---

### 10. Security & Compliance

- Customer photos encrypted at rest (Azure Blob, YETI-managed keys)
- All AI decisions logged immutably for dispute resolution
- Outfitter overrides logged with agent ID, reason, and timestamp
- Role-based access: customers see only their claims
- PII handled per YETI's data retention policy

---

### 11. Success Metrics

- 60%+ of claims auto-resolved without Outfitter involvement (90 days)
- Outfitter agreement with AI recommendation > 88%
- Average resolution time: under 24 hours (from current 3-5 days)
- Customer satisfaction on claim experience > 4.2/5
- Zero covered defects incorrectly auto-denied (zero false negatives)

---

### 12. Out of Scope (v1 POC)

- Native mobile app (web is mobile-responsive)
- Video damage submission
- Multilingual support
- Full ERP/order management integration
- AI retraining pipeline (Phase 2)

