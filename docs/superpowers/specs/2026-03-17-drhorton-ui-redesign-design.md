# D.R. Horton Vendor Intelligence — UI Redesign Spec

**Date:** 2026-03-17
**Scope:** Both demo polish and operational utility
**Files affected:** 10 UI files (1 new, 9 modified), 8 panels CSS-only refresh, 0 API changes

---

## Problem Statement

The current UI suffers from five core issues:

1. **Excessive vertical scrolling** — Cost panel detail expansions reach 2000px+. Budget panel dumps 150+ line items unpaginated.
2. **Shallow drill-down** — Clicking a category shows vendors/items inline, but you can't click through to a vendor profile or nested detail.
3. **Wasted horizontal space** — 1080px max-width leaves significant whitespace on modern monitors.
4. **No master-detail pattern** — Everything stacks vertically. Opening detail loses context of the parent list.
5. **Inconsistent visual hierarchy** — Card styles, spacing, typography, and interaction patterns vary across panels.

## Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Detail pattern | Sidebar flyout (right) | Keeps parent list visible, smooth animation for demos, clean dismiss |
| Layout width | Responsive breakpoints | Works on demo projectors and daily-use monitors |
| Budget table fix | Category cards + flyout | Consistent with flyout pattern, scannable default view |
| Visual refresh | Modern polish (no framework swap) | Keeps vanilla JS/CSS architecture, no bundler needed |

---

## 1. Layout Architecture

### Global Shell

```
┌──────────────────────────────────────────────────────────┐
│  Topbar: Logo + "Vendor Intelligence" + [Persona ▾]     │
├──────────────────────────────────────────────────────────┤
│  Nav tabs                                                │
├────────────────────────────────┬─────────────────────────┤
│  Main Content Area             │  Flyout Panel (420px)   │
│  Responsive: min 640px         │  Slides in/out 300ms    │
│  Fills remaining width         │  Independent scroll     │
├────────────────────────────────┴─────────────────────────┤
│  Status bar                                              │
└──────────────────────────────────────────────────────────┘
```

### Responsive Breakpoints

| Breakpoint | Container | Flyout |
|-----------|-----------|--------|
| < 1024px | 1080px max, flyout = overlay drawer | Full-width overlay |
| 1024-1440px | Fluid | 380px fixed |
| > 1440px | 1400px max centered | 420px fixed |

### Flyout Mechanics

- On screens >= 1024px: main content **compresses** when flyout opens (not overlaid) so list context stays visible
- On screens < 1024px: flyout becomes a **full-width overlay drawer** sliding up from bottom (main content is hidden behind it — acceptable tradeoff for small screens)
- Close via: X button, Escape key, clicking outside
- Supports nested drill-down (max 2 levels) with slide-left transition and back button
- Header shows breadcrumb: "Cost > Framing > Vendor: Builders FirstSource"
- Body scrolls independently from main content
- Bottom actions bar for "View all", "Export", etc.
- Accessibility: `role="dialog"`, `aria-modal="true"`, `aria-label` on flyout container. Focus trapped inside flyout when open. Focus returns to trigger element on close.
- "Max 2 levels deep" means 2 levels **within the flyout** (e.g., Region flyout → State drill-down is 2 levels). If a 3rd level is needed, navigate to the dedicated panel instead.

---

## 2. Flyout Content by Panel

| Panel | Click Target | Flyout Content |
|-------|-------------|---------------|
| Cost | Category bar | Benchmark stats, preferred vs secondary vendor cards (compact grid), top 10 line items, $/sqft |
| Cost | Division row | Division detail: spend by category, top vendors |
| Budget | Category card | Line items for that category, plan vs actual bars, variance highlights, search + sort |
| Geography | Region row | States, divisions, vendor coverage heatmap by category |
| Risk | Table row | Full vendor detail, concentration pie, alternative vendors, impact summary |
| Vendors | Vendor card | Full scorecard (cost/capacity/quality), project history, categories, load trend |
| Home | KPI card / alert | Contextual detail, or navigate to relevant panel with pre-applied filter |

---

## 3. Panel-by-Panel Changes

### Cost Panel (Panel 4)

**Current:** KPIs + 20 category bars + inline detail (2000px) + division table.

**Redesign:**
- KPI row: stays, upgraded card style
- Category bars: compressed to 32px row height (from 48px)
- Category click: opens **flyout** (benchmark stats, vendor comparison cards, top 10 line items)
- Division $/sqft table: moves below category list as **collapsible section** (default collapsed), shows top 5 rows with "Show all 14" expander
- Main content height: never exceeds ~900px

### Budget Panel (Panel 6 — file: `panel-variance.js`)

**Current:** 150+ rows in one unpaginated table.

**Redesign:**
- Top: Plan selector + KPI summary (total budget, actual, variance %)
- Below: **Category summary cards** in responsive grid (3-4 columns)
  - Each card: category name, budget vs actual mini bar, variance %, item count
  - Color-coded: green (under), amber (within 10%), red (over budget)
- Card click: opens **flyout** with line items for that category
- Flyout has: sortable columns (cost, variance, vendor) + search box

### Geography Panel (Panel 2)

**Current:** 16 region rows with bars, inline drill-down.

**Redesign:**
- KPI row stays
- Regions in tighter **card grid** (2 columns on wide screens)
- Region click: opens **flyout** with states, division breakdown, vendor coverage heatmap
- State click in flyout: nested drill-down (divisions + category spend)

### Risk Panel (Panel 11)

**Current:** Good table layout, basic "Items" button, no depth.

**Redesign:**
- Filter pills and KPI summary: stay
- Table: add sticky header + zebra striping
- Row click: opens **flyout** with vendor detail, concentration pie chart, alternative vendors, "what if unavailable" impact
- SOLE SOURCE rows: pulsing red indicator

### Vendors Panel (Panel 12)

**Current:** AI Advisor + Health Map sub-tabs. No drill-down on vendor cards.

**Redesign:**
- Health Map vendor card click: opens **flyout** with full scorecard, project history, categories, load trend
- AI Advisor: render recommendations in flyout instead of inline

### Home Panel (Panel 1)

**Current:** Good KPIs + alerts, but dead space and disconnected quick-actions.

**Redesign:**
- KPI cards: clickable — navigate to relevant panel with context/filter
- Alert items: clickable — open flyout with detail
- Quick-action buttons: integrated into KPI cards as "→" affordances
- Remove empty right column on Regional Director home

---

## 4. Visual Design System

### Color Palette

```
Primary Navy:     #0A1628
Secondary Navy:   #1E3A5F
Surface:          #FFFFFF
Surface Elevated: #F8FAFC
Border:           #E2E8F0

Accent Green:     #10B981 (savings, healthy, under budget)
Accent Red:       #EF4444 (critical, over budget)
Accent Amber:     #F59E0B (elevated, warning)
Accent Blue:      #3B82F6 (links, active)
Accent Purple:    #8B5CF6 (CFO accent)

Score Tier A:     #1E3A5F
Score Tier B:     #10B981
Score Tier C:     #F59E0B
Score Tier D:     #EF4444
```

### Typography

- Font: Inter (keep)
- Weights: 700 headings, 600 labels, 400 body, 300 secondary
- KPI values: 28px (up from 20px)
- Table line-height: 1.3
- Dollar/percent values: `font-variant-numeric: tabular-nums`

### Card System

- Border-radius: 12px (up from 8px)
- Shadow: `0 1px 3px rgba(0,0,0,0.04), 0 4px 12px rgba(0,0,0,0.03)`
- Hover: shadow increase + `translateY(-1px)` over 200ms
- Interactive cards: blue border on hover

### Micro-interactions

- Flyout slide-in: 300ms `cubic-bezier(0.4, 0, 0.2, 1)`
- Card hover lift: 200ms
- Category bar selection: blue left-border accent, 150ms fade
- KPI values: count-up animation on mount
- Table row hover: subtle `#F8FAFC` background transition
- Skeleton loaders: pulsing gray bars for async content (replace spinners)
- Flyout nested navigation: slide-left transition

### Data Visualization

- Bar charts: rounded caps (4px radius), gradient fills (navy → blue)
- Progress bars: 6px thin, smooth animation
- Tier badges: circular with subtle inner shadow
- Status pills: full rounded corners, lighter backgrounds

---

## 5. File Changes

### New Files

| File | Purpose |
|------|---------|
| `ui/flyout.js` | Reusable flyout component: mount, open, close, nested nav, breadcrumb |

### Modified Files

| File | Changes |
|------|---------|
| `ui/styles.css` | New design tokens, flyout styles, responsive breakpoints, card system, animations |
| `ui/shared.js` | Flyout integration hooks, responsive container logic |
| `ui/index4.html` | Flyout mount point, updated container classes |
| `ui/panels/panel-cost.js` | Move detail into flyout, compress bars, collapse division table |
| `ui/panels/panel-variance.js` | Replace table with category cards + flyout |
| `ui/panels/panel-geo.js` | Flyout for region drill-down |
| `ui/panels/panel-concentration.js` | Flyout for row detail |
| `ui/panels/panel-vendors.js` | Flyout for vendor scorecard |
| `ui/panels/panel-home.js` | Clickable KPIs, remove dead space |

### CSS-Only Refresh (no JS changes, design tokens apply automatically)

These panels get the updated card styles, typography, and colors through the global CSS changes but require no JavaScript modifications:

| File | Panel | Notes |
|------|-------|-------|
| `ui/panels/panel-ask.js` | Panel 8 — Ask/NL2SQL | Large file (50KB), functional as-is |
| `ui/panels/panel-rankings.js` | Panel 3 — Rankings | Card styles update via CSS |
| `ui/panels/panel-health.js` | Panel 5 — Health | Card styles update via CSS |
| `ui/panels/panel-procure.js` | Panel 7 — Procurement | Card styles update via CSS |
| `ui/panels/panel-dataapi.js` | Panel 9 — Data & API | Developer tool, low priority |
| `ui/panels/panel-notes.js` | Panel 10 — Signals | Card styles update via CSS |
| `ui/panels/panel-plans.js` | Panel 13 — Plans | Already well-structured |
| `ui/panels/panel-exec.js` | Panel 1 legacy | Superseded by panel-home.js |

### No Changes

- API endpoints (no backend changes)
- Panel mounting system (`window._panels`)
- Persona switching logic
- Data flow (`apiFetch()` calls)
- `ui/ops-command-center.js` — dev tool overlay, untouched

---

## 6. Build Order

1. **Design tokens + CSS system** — colors, typography, cards, responsive container, flyout styles
2. **Flyout component** — `flyout.js` with open/close/nested/breadcrumb
3. **Cost panel refactor** — highest-impact fix (move detail to flyout, compress bars, collapse division table)
4. **Budget panel refactor** — second-highest impact (category cards + flyout)
5. **Remaining panels** — Geography, Risk, Vendors, Home
6. **Polish pass** — animations, skeleton loaders, micro-interactions, edge cases
