# Project Requirements Definition (PRD)
## Project: YETI Outfitter Warranty Vision Assistant — DEMO

---

### 1. Business Problem (Based on YETI Outfitter Warranty Training)

YETI's Warranty Team manually reviews customer-submitted product photos to determine
if a defect qualifies for replacement under their Outfitter Warranty program.

The team must:
- Verify the product is a covered YETI model
- Confirm damage is a defect (not a scratch, puncture, or normal wear)
- Check the correct warranty period applies (5-year vs 3-year by product line)
- Decide: replace, deny, or escalate

**Demo ask:** Show that AI can look at a customer-submitted photo, identify the
YETI product, classify the damage against YETI's actual warranty rules, and
recommend APPROVE / DENY / ESCALATE — in under 10 seconds.

---

### 2. Demo Objectives

- Customer uploads photo of their YETI product
- AI identifies which YETI product line it belongs to (Tundra, Rambler, Hopper, etc.)
- AI classifies damage type against YETI's "not covered" list:
  - ❌ Punctures → DENY
  - ❌ Scratches → DENY
  - ❌ Normal wear and tear → DENY
  - ✅ Defect affecting performance → APPROVE or ESCALATE
- AI returns: product identified + damage classification + recommendation + reason

---

### 3. YETI Warranty Rules the AI Must Know (from Training Doc)

**5-Year Warranty Products:**
Tundra, Roadie, V Series, Tank, Silo, Ice, Rambler, Yonder,
LoadOut, Hondo, Trailhead Camp Chair, Boomer Dog Bowl

**3-Year Warranty Products:**
Hopper, Panga, Camino, SideKick Dry, Lowlands Blanket,
Trailhead Dog Bed, Crossroads

**Not Covered (Auto-Deny):**
- Punctures
- Scratches
- Normal wear and tear

**Required for Approval:**
- Product purchased from YETI website, store, or authorized dealer
- Used only as intended, care instructions followed
- Product must be returned (except custom drinkware + APO/DPO/FPO)

---

### 4. Demo Data Sources

- 10-15 sample YETI product photos (coolers, tumblers, bags)
- YETI product catalog as local JSON (product name → warranty period → category)
- YETI warranty rules as local JSON (covered defects vs excluded damage)
- No database, no SharePoint, no backend system

---

### 5. Required AI Capabilities

- **GPT-5 Vision:** Analyze product photo — identify product + damage
- **Rule matching:** Compare damage to YETI's covered/excluded list
- **Recommendation engine:** APPROVE / DENY / ESCALATE with plain-English reason

---

### 6. User Experience (Demo Simple)

- Single web page: upload photo → see result instantly
- Result card shows:
  - 🏷️ Product Identified: e.g. "YETI Rambler 30oz Tumbler"
  - ⏱️ Warranty Period: "5-Year Warranty"
  - 🔍 Damage Observed: "Lid seal deformation affecting insulation performance"
  - ✅ Recommendation: "APPROVE — performance defect, not excluded damage"
  - 📊 Confidence: 91%
- YETI brand colors (black, white, tan)
- No login required for demo

---

### 7. Success Criteria for Demo

- Correctly identifies product from photo > 85% accuracy on sample set
- Correctly classifies scratch/puncture as DENY
- Correctly classifies lid seal / structural defect as APPROVE
- Runs locally in under 5 minutes setup
- YETI stakeholders say "we want to see the full POC"

