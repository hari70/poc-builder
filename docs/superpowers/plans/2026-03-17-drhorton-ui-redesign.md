# D.R. Horton UI Redesign Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform the D.R. Horton Vendor Intelligence dashboard from a vertically-scrolling panel app into a responsive master-detail layout with sidebar flyout, modern visual design, and drill-down depth.

**Architecture:** Vanilla JS/CSS SPA. Add a reusable `flyout.js` component that all panels share. Update CSS design tokens for the visual refresh. Refactor Cost and Budget panels to use the flyout instead of inline detail expansions. No backend changes.

**Tech Stack:** Vanilla HTML/JS/CSS, Inter font, CSS custom properties, CSS Grid/Flexbox, FastAPI backend (unchanged)

**Spec:** `docs/superpowers/specs/2026-03-17-drhorton-ui-redesign-design.md`

**Key files (all under `/Users/harit/AI-Projects/poc-builder/output/drhorton-demo/`):**
- `ui/index4.html` — SPA entry, panel mount points
- `ui/shared.js` — panel registry, persona switcher, helpers
- `ui/styles.css` — all CSS (28KB)
- `ui/panels/panel-cost.js` — Cost panel (518 lines, main scrolling offender)
- `ui/panels/panel-variance.js` — Budget panel (150+ row table)
- `ui/panels/panel-geo.js` — Geography
- `ui/panels/panel-concentration.js` — Risk
- `ui/panels/panel-vendors.js` — Vendors (23KB)
- `ui/panels/panel-home.js` — Home (18KB)

---

## Chunk 1: Foundation — Design Tokens + Responsive Layout + Flyout Component

### Task 1: Update CSS Design Tokens

**Files:**
- Modify: `ui/styles.css:8-46` (`:root` custom properties)

- [ ] **Step 1: Update the `:root` CSS custom properties block**

Replace the existing `:root` block in `ui/styles.css` (lines 8-46) with the new design tokens. Keep all existing variables that other panels depend on, but add the new ones:

```css
:root {
  /* Brand — refined palette */
  --navy:            #0A1628;
  --navy-dark:       #060d17;
  --navy-mid:        #1E3A5F;
  --navy-tint:       #eef2fb;

  /* Active persona accent — switches via body class */
  --persona-active:  #0A1628;

  /* Status */
  --green:           #10B981;
  --red:             #EF4444;
  --amber:           #F59E0B;
  --purple:          #8B5CF6;
  --blue:            #3B82F6;

  /* Surface */
  --border:          #E2E8F0;
  --surface:         #ffffff;
  --bg:              #F8FAFC;
  --text:            #111827;
  --muted:           #6b7280;
  --subtle:          #9ca3af;

  /* Persona accent colors */
  --persona-state:    #10B981;
  --persona-regional: #8B5CF6;
  --persona-cfo:      #b45309;

  /* Score tier colors */
  --tier-a:          #1E3A5F;
  --tier-b:          #10B981;
  --tier-c:          #F59E0B;
  --tier-d:          #EF4444;

  /* Medallion layer colors */
  --bronze-color:    #cd7f32;
  --silver-color:    #9ca3af;
  --gold-color:      #f59e0b;

  /* Card system */
  --card-radius:     12px;
  --card-shadow:     0 1px 3px rgba(0,0,0,0.04), 0 4px 12px rgba(0,0,0,0.03);
  --card-shadow-hover: 0 2px 8px rgba(0,0,0,0.08), 0 8px 24px rgba(0,0,0,0.06);

  /* Flyout */
  --flyout-width:    420px;
  --flyout-shadow:   -4px 0 24px rgba(0,0,0,0.08);
  --flyout-duration: 300ms;
  --flyout-easing:   cubic-bezier(0.4, 0, 0.2, 1);

  /* Layout */
  --page-max:        1400px;
  --topbar-h:        56px;
  --nav-h:           48px;
  --status-h:        32px;
}
```

Also update the persona body class overrides (lines 49-52):

```css
body.persona-state    { --persona-active: #10B981; }
body.persona-regional { --persona-active: #8B5CF6; }
body.persona-cfo      { --persona-active: #b45309; }
body.persona-all      { --persona-active: #1E3A5F; }
```

- [ ] **Step 2: Verify the page still loads**

Open `http://localhost:8000` in the browser. All existing panels should render. Colors will shift slightly but nothing should break.

- [ ] **Step 3: Commit**

```bash
git add output/drhorton-demo/ui/styles.css
git commit -m "style: update CSS design tokens for UI redesign"
```

---

### Task 2: Update Card System + Typography CSS

**Files:**
- Modify: `ui/styles.css` — find the existing `.card` rule and update it; add new utility classes

- [ ] **Step 1: Update `.card` styles**

Find the existing `.card` CSS rule in styles.css and replace it with:

```css
.card {
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--card-radius);
  box-shadow: var(--card-shadow);
  margin-bottom: 16px;
  overflow: hidden;
  transition: box-shadow 0.2s ease, transform 0.2s ease;
}

.card--interactive {
  cursor: pointer;
}

.card--interactive:hover {
  box-shadow: var(--card-shadow-hover);
  transform: translateY(-1px);
  border-color: var(--blue);
}
```

- [ ] **Step 2: Add typography utilities**

Append to styles.css:

```css
/* ── Typography Refinements ──────────────────────────────────────────── */
.kpi-val {
  font-size: 28px;
  font-weight: 800;
  font-variant-numeric: tabular-nums;
}

.text-tabular {
  font-variant-numeric: tabular-nums;
}

/* ── Skeleton loader ─────────────────────────────────────────────────── */
@keyframes skeleton-pulse {
  0%, 100% { opacity: 0.4; }
  50% { opacity: 0.8; }
}

.skeleton {
  background: linear-gradient(90deg, #e2e8f0 25%, #f1f5f9 50%, #e2e8f0 75%);
  background-size: 200% 100%;
  animation: skeleton-pulse 1.5s ease-in-out infinite;
  border-radius: 6px;
}

.skeleton-line {
  height: 14px;
  margin-bottom: 8px;
}

.skeleton-line--short { width: 40%; }
.skeleton-line--medium { width: 70%; }
.skeleton-line--full { width: 100%; }

/* ── Collapsible section ─────────────────────────────────────────────── */
.collapsible-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 16px;
  cursor: pointer;
  border-radius: 8px;
  transition: background 0.15s;
  user-select: none;
}

.collapsible-header:hover {
  background: var(--bg);
}

.collapsible-chevron {
  transition: transform 0.2s;
  font-size: 14px;
  color: var(--muted);
}

.collapsible-body {
  max-height: 0;
  overflow: hidden;
  transition: max-height 0.3s var(--flyout-easing);
}

.collapsible-body.open {
  max-height: 2000px;
}
```

- [ ] **Step 3: Verify cards look updated**

Open the app, switch to CFO > Home. KPI cards and alert cards should have the new 12px radius and refined shadows.

- [ ] **Step 4: Commit**

```bash
git add output/drhorton-demo/ui/styles.css
git commit -m "style: update card system, typography, add skeleton loader"
```

---

### Task 3: Responsive Page Layout

**Files:**
- Modify: `ui/styles.css:98-103` (`.page` rule)
- Modify: `ui/index4.html:123-137` (panel container)

- [ ] **Step 1: Update `.page` layout CSS**

Replace the `.page` rule in styles.css:

```css
/* ── Page Layout — responsive with flyout support ─────────────────── */
.page {
  max-width: var(--page-max);
  margin: 0 auto;
  padding: 20px 24px 60px;
  display: flex;
  gap: 0;
  transition: padding-right var(--flyout-duration) var(--flyout-easing);
}

/* When flyout is open, compress main content */
body.flyout-open .page {
  padding-right: calc(var(--flyout-width) + 24px);
}

/* Main content area — takes remaining width */
.page-main {
  flex: 1;
  min-width: 0;
}

/* Responsive: on small screens, don't compress */
@media (max-width: 1023px) {
  .page {
    max-width: 1080px;
    padding: 16px 16px 60px;
  }
  body.flyout-open .page {
    padding-right: 16px;
  }
}
```

- [ ] **Step 2: Wrap panel mount points in `.page-main`**

In `ui/index4.html`, wrap all panel divs inside a `.page-main` div:

Change lines 123-137 from:
```html
<div class="page">
  <div id="panel-1"  class="panel"></div>
  ...
  <div id="panel-13" class="panel"></div>
</div>
```

To:
```html
<div class="page">
  <div class="page-main">
    <div id="panel-1"  class="panel"></div>
    <div id="panel-2"  class="panel"></div>
    <div id="panel-3"  class="panel"></div>
    <div id="panel-4"  class="panel"></div>
    <div id="panel-5"  class="panel"></div>
    <div id="panel-6"  class="panel"></div>
    <div id="panel-7"  class="panel"></div>
    <div id="panel-8"  class="panel"></div>
    <div id="panel-9"  class="panel"></div>
    <div id="panel-10" class="panel"></div>
    <div id="panel-11" class="panel"></div>
    <div id="panel-12" class="panel"></div>
    <div id="panel-13" class="panel"></div>
  </div>
</div>

<!-- Flyout container — outside .page-main, positioned fixed -->
<div id="flyout-root"></div>
```

- [ ] **Step 3: Update `shared.js` to close flyout on panel switch**

In `ui/shared.js`, update the `showPanel` function (around line 50) to close the flyout when switching panels:

Add this line right after `window._currentPanel = n;` (line 51):

```javascript
if (window.Flyout && window.Flyout.isOpen()) window.Flyout.close();
```

- [ ] **Step 4: Add flyout script tag**

In `ui/index4.html`, add the flyout script right after `shared.js` (line 151):

```html
<script src="/ui/shared.js?v=20260317e"></script>
<script src="/ui/flyout.js?v=20260317e"></script>
```

- [ ] **Step 4: Verify layout still works**

Open the app. All panels should render in the wider container. Content should be wider on large screens.

- [ ] **Step 5: Commit**

```bash
git add output/drhorton-demo/ui/index4.html output/drhorton-demo/ui/styles.css
git commit -m "layout: responsive page container with flyout mount point"
```

---

### Task 4: Build the Flyout Component

**Files:**
- Create: `ui/flyout.js`

- [ ] **Step 1: Create `flyout.js`**

Create `output/drhorton-demo/ui/flyout.js`:

```javascript
/**
 * Flyout — Reusable sidebar detail panel
 *
 * Usage:
 *   window.Flyout.open({
 *     title: 'Framing',
 *     subtitle: '16783 records',
 *     breadcrumb: ['Cost', 'Framing'],
 *     render: function(bodyEl) { bodyEl.innerHTML = '...'; },
 *     onClose: function() { ... }
 *   });
 *
 *   window.Flyout.close();
 *   window.Flyout.pushLevel({ title, render });  // nested drill-down
 *   window.Flyout.popLevel();                     // back one level
 */
(function () {
  'use strict';

  var _root = null;       // #flyout-root element
  var _overlay = null;    // backdrop (mobile only)
  var _container = null;  // .flyout-container
  var _stack = [];         // navigation stack [{title, subtitle, breadcrumb, render, onClose}]
  var _triggerEl = null;   // element that opened the flyout (for focus return)
  var _isOpen = false;

  function _init() {
    _root = document.getElementById('flyout-root');
    if (!_root) return;

    _root.innerHTML = [
      '<div class="flyout-overlay" id="flyout-overlay"></div>',
      '<div class="flyout-container" id="flyout-container" role="dialog" aria-modal="true" aria-label="Detail panel">',
        '<div class="flyout-header" id="flyout-header"></div>',
        '<div class="flyout-body" id="flyout-body"></div>',
      '</div>',
    ].join('');

    _overlay = _root.querySelector('#flyout-overlay');
    _container = _root.querySelector('#flyout-container');

    // Close on overlay click
    _overlay.addEventListener('click', function () { window.Flyout.close(); });

    // Close on Escape
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && _isOpen) {
        e.preventDefault();
        window.Flyout.close();
      }
    });
  }

  function _renderHeader() {
    var header = _container.querySelector('#flyout-header');
    var current = _stack[_stack.length - 1];
    if (!current) return;

    var backBtn = _stack.length > 1
      ? '<button class="flyout-back" onclick="window.Flyout.popLevel()" aria-label="Go back">' +
        '<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M10 12L6 8l4-4" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></svg>' +
        '</button>'
      : '';

    var breadcrumb = '';
    if (current.breadcrumb && current.breadcrumb.length > 0) {
      breadcrumb = '<div class="flyout-breadcrumb">' +
        current.breadcrumb.map(function (b, i) {
          return (i > 0 ? '<span class="flyout-breadcrumb-sep">›</span>' : '') +
            '<span>' + b + '</span>';
        }).join('') +
        '</div>';
    }

    header.innerHTML = [
      '<div class="flyout-header-left">',
        backBtn,
        '<div class="flyout-header-titles">',
          breadcrumb,
          '<div class="flyout-title">' + (current.title || '') + '</div>',
          (current.subtitle ? '<div class="flyout-subtitle">' + current.subtitle + '</div>' : ''),
        '</div>',
      '</div>',
      '<button class="flyout-close" onclick="window.Flyout.close()" aria-label="Close panel">',
        '<svg width="16" height="16" viewBox="0 0 16 16" fill="none"><path d="M12 4L4 12M4 4l8 8" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/></svg>',
      '</button>',
    ].join('');
  }

  function _renderBody() {
    var body = _container.querySelector('#flyout-body');
    var current = _stack[_stack.length - 1];
    if (!current) return;

    body.innerHTML = '';
    if (typeof current.render === 'function') {
      current.render(body);
    }
  }

  window.Flyout = {
    open: function (opts) {
      if (!_root) _init();
      if (!_container) return;

      _triggerEl = document.activeElement;
      _stack = [opts];
      _isOpen = true;

      document.body.classList.add('flyout-open');
      _container.classList.add('open');
      _overlay.classList.add('open');

      _renderHeader();
      _renderBody();

      // Focus the close button
      var closeBtn = _container.querySelector('.flyout-close');
      if (closeBtn) closeBtn.focus();
    },

    close: function () {
      if (!_isOpen) return;
      _isOpen = false;

      var current = _stack[_stack.length - 1];
      if (current && typeof current.onClose === 'function') {
        current.onClose();
      }

      document.body.classList.remove('flyout-open');
      _container.classList.remove('open');
      _overlay.classList.remove('open');

      _stack = [];

      // Return focus
      if (_triggerEl && typeof _triggerEl.focus === 'function') {
        _triggerEl.focus();
      }
    },

    pushLevel: function (opts) {
      if (_stack.length >= 2) {
        // Max 2 levels — navigate to panel instead
        console.warn('Flyout: max 2 levels reached');
        return;
      }
      _stack.push(opts);
      _renderHeader();

      // Animate slide-left
      var body = _container.querySelector('#flyout-body');
      body.style.transform = 'translateX(-20px)';
      body.style.opacity = '0';
      setTimeout(function () {
        _renderBody();
        body.style.transition = 'transform 0.2s ease, opacity 0.2s ease';
        body.style.transform = 'translateX(0)';
        body.style.opacity = '1';
        setTimeout(function () { body.style.transition = ''; }, 200);
      }, 50);
    },

    popLevel: function () {
      if (_stack.length <= 1) return;
      var popped = _stack.pop();
      if (popped && typeof popped.onClose === 'function') popped.onClose();

      _renderHeader();

      // Animate slide-right (back)
      var body = _container.querySelector('#flyout-body');
      body.style.transform = 'translateX(20px)';
      body.style.opacity = '0';
      setTimeout(function () {
        _renderBody();
        body.style.transition = 'transform 0.2s ease, opacity 0.2s ease';
        body.style.transform = 'translateX(0)';
        body.style.opacity = '1';
        setTimeout(function () { body.style.transition = ''; }, 200);
      }, 50);
    },

    isOpen: function () { return _isOpen; },

    /** Helper: render a skeleton loading state in the flyout body */
    renderSkeleton: function (bodyEl, lines) {
      lines = lines || 5;
      var html = '<div style="padding:20px">';
      for (var i = 0; i < lines; i++) {
        var w = i === 0 ? 'skeleton-line--short' : (i % 3 === 0 ? 'skeleton-line--full' : 'skeleton-line--medium');
        html += '<div class="skeleton skeleton-line ' + w + '"></div>';
      }
      html += '</div>';
      bodyEl.innerHTML = html;
    },
  };

  // Auto-init on DOMContentLoaded if #flyout-root exists
  document.addEventListener('DOMContentLoaded', function () { _init(); });
})();
```

- [ ] **Step 2: Add flyout CSS to styles.css**

Append to `ui/styles.css`:

```css
/* ==========================================================================
   FLYOUT — Sidebar detail panel
   ========================================================================== */
.flyout-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.15);
  backdrop-filter: blur(2px);
  z-index: 200;
  opacity: 0;
  pointer-events: none;
  transition: opacity var(--flyout-duration) var(--flyout-easing);
}

.flyout-overlay.open {
  opacity: 1;
  pointer-events: auto;
}

/* On wide screens, overlay is subtle (content compresses) */
@media (min-width: 1024px) {
  .flyout-overlay.open {
    opacity: 0;
    pointer-events: none;
  }
}

.flyout-container {
  position: fixed;
  top: calc(var(--topbar-h) + var(--nav-h));
  right: 0;
  bottom: var(--status-h);
  width: var(--flyout-width);
  background: var(--surface);
  border-left: 1px solid var(--border);
  box-shadow: var(--flyout-shadow);
  z-index: 210;
  display: flex;
  flex-direction: column;
  transform: translateX(100%);
  transition: transform var(--flyout-duration) var(--flyout-easing);
}

.flyout-container.open {
  transform: translateX(0);
}

/* ── Flyout header ──────────────────────────────────────────────────── */
.flyout-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 20px;
  border-bottom: 1px solid var(--border);
  background: var(--bg);
  flex-shrink: 0;
}

.flyout-header-left {
  display: flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
  flex: 1;
}

.flyout-header-titles {
  min-width: 0;
}

.flyout-breadcrumb {
  display: flex;
  gap: 4px;
  font-size: 11px;
  color: var(--muted);
  margin-bottom: 2px;
}

.flyout-breadcrumb-sep {
  color: var(--subtle);
}

.flyout-title {
  font-size: 16px;
  font-weight: 700;
  color: var(--text);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.flyout-subtitle {
  font-size: 12px;
  color: var(--muted);
  margin-top: 1px;
}

.flyout-back {
  width: 28px;
  height: 28px;
  border: 1px solid var(--border);
  border-radius: 6px;
  background: var(--surface);
  color: var(--text);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  transition: background 0.15s, border-color 0.15s;
}

.flyout-back:hover {
  background: var(--bg);
  border-color: var(--blue);
}

.flyout-close {
  width: 28px;
  height: 28px;
  border: 1px solid var(--border);
  border-radius: 6px;
  background: var(--surface);
  color: var(--muted);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  transition: background 0.15s, color 0.15s;
}

.flyout-close:hover {
  background: #fef2f2;
  color: var(--red);
}

/* ── Flyout body ────────────────────────────────────────────────────── */
.flyout-body {
  flex: 1;
  overflow-y: auto;
  padding: 20px;
}

/* ── Flyout internal components ──────────────────────────────────────── */
.flyout-stat-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px;
  margin-bottom: 16px;
}

.flyout-stat {
  padding: 10px 12px;
  border-radius: 8px;
  background: var(--bg);
  border: 1px solid var(--border);
}

.flyout-stat-label {
  font-size: 10px;
  font-weight: 700;
  color: var(--muted);
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.flyout-stat-value {
  font-size: 18px;
  font-weight: 800;
  margin-top: 2px;
  font-variant-numeric: tabular-nums;
}

.flyout-section {
  margin-bottom: 20px;
}

.flyout-section-title {
  font-size: 11px;
  font-weight: 700;
  color: var(--muted);
  text-transform: uppercase;
  letter-spacing: 0.5px;
  margin-bottom: 8px;
}

.flyout-vendor-row {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px 0;
  border-bottom: 1px solid var(--border);
  cursor: pointer;
  transition: background 0.1s;
}

.flyout-vendor-row:hover {
  background: var(--bg);
  margin: 0 -20px;
  padding-left: 20px;
  padding-right: 20px;
}

.flyout-vendor-row:last-child {
  border-bottom: none;
}

/* ── Responsive: mobile overlay drawer ──────────────────────────────── */
@media (max-width: 1023px) {
  .flyout-container {
    top: auto;
    bottom: 0;
    left: 0;
    right: 0;
    width: 100%;
    height: 85vh;
    border-left: none;
    border-top: 1px solid var(--border);
    border-radius: 16px 16px 0 0;
    transform: translateY(100%);
  }

  .flyout-container.open {
    transform: translateY(0);
  }

  .flyout-overlay.open {
    opacity: 1;
    pointer-events: auto;
  }
}
```

- [ ] **Step 3: Test the flyout**

Open browser console and run:
```javascript
window.Flyout.open({
  title: 'Test Flyout',
  subtitle: 'This is a test',
  breadcrumb: ['Cost', 'Framing'],
  render: function(body) { body.innerHTML = '<p style="padding:20px">Flyout works!</p>'; }
});
```

The flyout should slide in from the right. Press Escape to close. Main content should compress on wide screens.

- [ ] **Step 4: Commit**

```bash
git add output/drhorton-demo/ui/flyout.js output/drhorton-demo/ui/styles.css
git commit -m "feat: add reusable flyout sidebar component with responsive support"
```

---

## Chunk 2: Cost Panel Refactor (Highest Impact)

### Task 5: Refactor Cost Panel to Use Flyout

**Files:**
- Modify: `ui/panels/panel-cost.js`

This is the biggest change. The current `_selectCategory()` renders a 2000px+ inline detail card. We need to move that rendering into the flyout.

- [ ] **Step 1: Update `_selectCategory` to open flyout instead of inline detail**

Replace the `_selectCategory` method (starting around line 181) with:

```javascript
_selectCategory: function(root, cat, catData, barEl) {
  var self = this;

  // Toggle off if same category clicked
  if (this._selectedCat === cat) {
    this._selectedCat = null;
    this._clearSelection(root);
    window.Flyout.close();
    return;
  }

  this._selectedCat = cat;
  this._clearSelection(root);

  // Highlight selected bar
  barEl.style.background = '#eff6ff';
  barEl.style.borderColor = 'var(--blue)';
  var chevron = barEl.querySelector('.p4-chevron');
  if (chevron) chevron.style.transform = 'rotate(90deg)';

  // Open flyout with loading state
  window.Flyout.open({
    title: cat,
    subtitle: (catData.record_count || 0) + ' records \u00b7 ' + (catData.unique_vendors || 0) + ' vendors',
    breadcrumb: ['Cost', cat],
    render: function(bodyEl) {
      window.Flyout.renderSkeleton(bodyEl, 8);
      self._loadCategoryDetail(bodyEl, cat, catData);
    },
    onClose: function() {
      self._selectedCat = null;
      self._clearSelection(root);
    }
  });
},
```

- [ ] **Step 2: Create `_loadCategoryDetail` method**

Add a new method after `_selectCategory`:

```javascript
_loadCategoryDetail: function(bodyEl, cat, catData) {
  var self = this;

  Promise.allSettled([
    window.apiFetch('/gold/categories/' + encodeURIComponent(cat) + '/vendors'),
    window.apiFetch('/silver/categories/' + encodeURIComponent(cat) + '/drill?top_n=15'),
  ]).then(function(results) {
    if (self._selectedCat !== cat) return;

    var vendorData = results[0].status === 'fulfilled' ? results[0].value : null;
    var drillData  = results[1].status === 'fulfilled' ? results[1].value : null;

    bodyEl.innerHTML = self._renderFlyoutDetail(cat, catData, vendorData, drillData);
  });
},
```

- [ ] **Step 3: Create `_renderFlyoutDetail` method**

Add a new method that renders content specifically for the flyout's 420px width:

```javascript
_renderFlyoutDetail: function(cat, catData, vendorData, drillData) {
  var sv = catData.savings_pct != null ? parseFloat(catData.savings_pct) : null;
  var hasSavings = sv !== null && catData.preferred_avg_cost > 0 && catData.secondary_avg_cost > 0;

  // Compact stat grid (2x2)
  var statsHtml = '';
  if (hasSavings) {
    var isWin = sv > 0;
    statsHtml = [
      '<div class="flyout-stat-grid">',
        '<div class="flyout-stat">',
          '<div class="flyout-stat-label">Preferred Avg</div>',
          '<div class="flyout-stat-value" style="color:' + (isWin ? 'var(--green)' : 'var(--red)') + '">' + window.fmtMoney(catData.preferred_avg_cost) + '</div>',
        '</div>',
        '<div class="flyout-stat">',
          '<div class="flyout-stat-label">Secondary Avg</div>',
          '<div class="flyout-stat-value">' + window.fmtMoney(catData.secondary_avg_cost) + '</div>',
        '</div>',
        '<div class="flyout-stat" style="background:' + (isWin ? '#f0fdf4' : '#fef2f2') + ';border-color:' + (isWin ? '#a7f3d0' : '#fca5a5') + '">',
          '<div class="flyout-stat-label" style="color:' + (isWin ? '#065f46' : '#991b1b') + '">' + (isWin ? 'Savings' : 'Premium') + '</div>',
          '<div class="flyout-stat-value" style="color:' + (isWin ? 'var(--green)' : 'var(--red)') + '">' + (isWin ? '' : '+') + Math.abs(sv).toFixed(1) + '%</div>',
        '</div>',
        '<div class="flyout-stat">',
          '<div class="flyout-stat-label">Total Spend</div>',
          '<div class="flyout-stat-value">' + window.fmtMoney(catData.total_spend) + '</div>',
        '</div>',
      '</div>',
    ].join('');
  } else {
    statsHtml = [
      '<div class="flyout-stat-grid">',
        '<div class="flyout-stat"><div class="flyout-stat-label">Total Spend</div><div class="flyout-stat-value">' + window.fmtMoney(catData.total_spend) + '</div></div>',
        '<div class="flyout-stat"><div class="flyout-stat-label">Records</div><div class="flyout-stat-value">' + (catData.record_count || 0) + '</div></div>',
        '<div class="flyout-stat"><div class="flyout-stat-label">Vendors</div><div class="flyout-stat-value">' + (catData.unique_vendors || 0) + '</div></div>',
        (catData.avg_committed_per_sqft > 0 ? '<div class="flyout-stat" style="background:#f5f3ff;border-color:#c4b5fd"><div class="flyout-stat-label" style="color:#5b21b6">$/Sqft</div><div class="flyout-stat-value" style="color:#5b21b6">$' + catData.avg_committed_per_sqft.toFixed(2) + '</div></div>' : '<div class="flyout-stat"><div class="flyout-stat-label">Coverage</div><div class="flyout-stat-value">' + (catData.unique_vendors || 0) + '</div></div>'),
      '</div>',
    ].join('');
  }

  // Vendor lists (compact for flyout)
  var vendorHtml = this._renderFlyoutVendors(vendorData);

  // Line items (compact table)
  var itemsHtml = this._renderFlyoutItems(drillData);

  return statsHtml + vendorHtml + itemsHtml;
},
```

- [ ] **Step 4: Create `_renderFlyoutVendors` method**

```javascript
_renderFlyoutVendors: function(data) {
  if (!data || !data.vendors || data.vendors.length === 0) {
    return '<div class="flyout-section"><div style="padding:12px;text-align:center;color:var(--muted);font-size:12px;background:var(--bg);border-radius:8px">No vendor data</div></div>';
  }

  var preferred = data.vendors.filter(function(v) { return (v.vendor_tier || '').toLowerCase() === 'preferred'; });
  var secondary = data.vendors.filter(function(v) { return (v.vendor_tier || '').toLowerCase() !== 'preferred'; });

  function renderRow(v, i) {
    var score = v.composite_score_cat || 0;
    var tierLetter = v.score_tier_cat || '?';
    var tierColor = tierLetter === 'A' ? 'var(--tier-a)' : tierLetter === 'B' ? 'var(--tier-b)' : tierLetter === 'C' ? 'var(--tier-c)' : 'var(--tier-d)';

    return [
      '<div class="flyout-vendor-row">',
        '<div style="width:20px;height:20px;border-radius:50%;background:' + tierColor + ';color:#fff;font-size:9px;font-weight:800;display:flex;align-items:center;justify-content:center;flex-shrink:0">' + (i + 1) + '</div>',
        '<div style="flex:1;min-width:0">',
          '<div style="font-size:12px;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">' + (v.vendor_name || v.vendor_id) + '</div>',
          '<div style="font-size:10px;color:var(--muted)">' + tierLetter + '-Tier \u00b7 ' + Math.round(score) + '</div>',
        '</div>',
        '<div style="font-size:12px;font-weight:700;font-variant-numeric:tabular-nums;flex-shrink:0">' + (v.avg_cost != null ? window.fmtMoney(v.avg_cost) : '\u2014') + '</div>',
      '</div>',
    ].join('');
  }

  var html = '';

  if (preferred.length > 0) {
    html += '<div class="flyout-section">';
    html += '<div class="flyout-section-title">Preferred Vendors (' + preferred.length + ')</div>';
    html += preferred.slice(0, 6).map(renderRow).join('');
    if (preferred.length > 6) html += '<div style="font-size:11px;color:var(--blue);padding:8px 0;cursor:pointer">+ ' + (preferred.length - 6) + ' more</div>';
    html += '</div>';
  }

  if (secondary.length > 0) {
    html += '<div class="flyout-section">';
    html += '<div class="flyout-section-title">Secondary Vendors (' + secondary.length + ')</div>';
    html += secondary.slice(0, 6).map(renderRow).join('');
    if (secondary.length > 6) html += '<div style="font-size:11px;color:var(--blue);padding:8px 0;cursor:pointer">+ ' + (secondary.length - 6) + ' more</div>';
    html += '</div>';
  }

  return html;
},
```

- [ ] **Step 5: Create `_renderFlyoutItems` method**

```javascript
_renderFlyoutItems: function(data) {
  if (!data || !data.items || data.items.length === 0) return '';

  var rows = data.items.slice(0, 10).map(function(item) {
    var tierBadge = (item.vendor_tier || '').toLowerCase() === 'preferred'
      ? '<span style="font-size:9px;font-weight:700;color:var(--tier-a);background:var(--navy-tint);padding:1px 5px;border-radius:3px">VP</span>'
      : '<span style="font-size:9px;font-weight:700;color:var(--muted);background:#f1f5f9;padding:1px 5px;border-radius:3px">SV</span>';

    return [
      '<tr style="font-size:11px;border-bottom:1px solid var(--border)">',
        '<td style="padding:6px 4px;max-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + (item.item_description || '') + '">' + (item.item_description || '\u2014') + '</td>',
        '<td style="padding:6px 4px;max-width:100px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap" title="' + (item.vendor_name || '') + '">' + (item.vendor_name || '') + '</td>',
        '<td style="padding:6px 4px;text-align:center">' + tierBadge + '</td>',
        '<td style="padding:6px 4px;text-align:right;font-variant-numeric:tabular-nums;font-weight:600">' + window.fmtMoney(item.avg_cost || 0) + '</td>',
      '</tr>',
    ].join('');
  }).join('');

  return [
    '<div class="flyout-section">',
      '<div class="flyout-section-title">Top Line Items</div>',
      '<table style="width:100%;border-collapse:collapse">',
        '<thead><tr style="font-size:10px;font-weight:700;color:var(--muted);text-transform:uppercase;letter-spacing:.5px;border-bottom:2px solid var(--border)">',
          '<th style="padding:6px 4px;text-align:left">Item</th>',
          '<th style="padding:6px 4px;text-align:left">Vendor</th>',
          '<th style="padding:6px 4px;text-align:center">Tier</th>',
          '<th style="padding:6px 4px;text-align:right">Avg Cost</th>',
        '</tr></thead>',
        '<tbody>' + rows + '</tbody>',
      '</table>',
    '</div>',
  ].join('');
},
```

- [ ] **Step 6: Compress category bar height to 32px**

In the `_renderBars` method, update the bar row styling. Change the padding from `6px 10px` to `4px 10px` and add `line-height:1.2` to make rows more compact:

```javascript
'  style="cursor:pointer;padding:4px 10px;border-radius:6px;transition:background .15s;border:2px solid transparent;line-height:1.2">',
```

Also add `max-height: 860px; overflow-y: auto` to the card body wrapping the bars to prevent the category list from growing too tall:

In `_renderBars`, change the card-body wrapper:
```javascript
'<div class="card-body" style="padding:8px 16px;max-height:860px;overflow-y:auto">' + barsHtml + '</div>',
```

- [ ] **Step 7: Remove the old inline `#p4-detail` div from `_render`**

In the `_render` method (around line 63-72), remove the `#p4-detail` div since details now go in the flyout:

Change:
```javascript
'<div id="p4-detail"></div>',
```
To:
```javascript
// Detail is now rendered in the flyout
```

- [ ] **Step 8: Make the division $/sqft table collapsible with top-5 truncation**

In the `_render` method, replace the division compare container:

Change:
```javascript
'<div id="p4-div-compare" style="margin-top:24px">' + window.spinnerHtml + '</div>',
```
To:
```javascript
'<div style="margin-top:20px">',
  '<div class="collapsible-header" onclick="this.nextElementSibling.classList.toggle(\'open\');this.querySelector(\'.collapsible-chevron\').style.transform=this.nextElementSibling.classList.contains(\'open\')?\'rotate(90deg)\':\'\'">',
    '<div>',
      '<div style="font-size:14px;font-weight:700">$/Sqft by Division</div>',
      '<div style="font-size:12px;color:var(--muted)">Cost comparison across all divisions</div>',
    '</div>',
    '<span class="collapsible-chevron">\u203a</span>',
  '</div>',
  '<div class="collapsible-body" id="p4-div-compare"></div>',
'</div>',
```

Also update `_loadDivisionCompare` (or equivalent method that renders the division table) to show only the first 5 rows by default with a "Show all N divisions" button:

```javascript
// After rendering the table rows, truncate to 5:
var allRows = tableBody.querySelectorAll('tr');
var total = allRows.length;
if (total > 5) {
  for (var i = 5; i < total; i++) allRows[i].style.display = 'none';
  var showAllBtn = document.createElement('div');
  showAllBtn.style.cssText = 'padding:8px 16px;text-align:center;font-size:12px;color:var(--blue);cursor:pointer;font-weight:600';
  showAllBtn.textContent = 'Show all ' + total + ' divisions';
  showAllBtn.onclick = function() {
    for (var i = 5; i < total; i++) allRows[i].style.display = '';
    showAllBtn.remove();
  };
  tableBody.parentElement.after(showAllBtn);
}
```

Note: `_clearSelection` already exists in the current `panel-cost.js` at line 222. It resets bar styles. No need to create it.

- [ ] **Step 9: Test the cost panel flyout**

Open app as CFO, click Cost tab, click "Framing". The flyout should slide in from the right showing benchmark stats, vendor list, and line items. The main content should compress. The division table should be collapsed by default.

- [ ] **Step 10: Commit**

```bash
git add output/drhorton-demo/ui/panels/panel-cost.js
git commit -m "feat: refactor Cost panel to use flyout for category drill-down"
```

---

## Chunk 3: Budget Panel Refactor

> **Implementation note:** Tasks 6-10 follow the same flyout pattern established in Task 5 (Cost panel). The implementer should use Task 5's code as a reference for the `window.Flyout.open()` call pattern, `_renderFlyout*` method structure, and data fetching approach. These tasks specify what content to render in the flyout; the how follows Task 5's established pattern.

### Task 6: Refactor Budget Panel (panel-variance.js)

**Files:**
- Modify: `ui/panels/panel-variance.js`

The current panel renders 150+ rows in one giant table. We need to replace it with category summary cards that open the flyout.

- [ ] **Step 1: Read the current panel-variance.js fully**

Read the entire file to understand the current data flow, API calls, and rendering logic before modifying.

- [ ] **Step 2: Refactor the main render to show category cards instead of a flat table**

After the KPI summary section, instead of rendering all line items in a table, group them by category and render as a card grid. Each card shows: category name, budget vs actual mini bar, variance %, and item count.

The key changes:
1. Group the `items` array by `cost_category`
2. Render each group as a clickable card in a CSS grid (3 columns)
3. Color-code cards: green (under budget), amber (within 10%), red (over budget)
4. On card click, open the flyout with that category's line items

The card click handler should call:
```javascript
window.Flyout.open({
  title: categoryName,
  subtitle: itemCount + ' line items',
  breadcrumb: ['Budget', categoryName],
  render: function(bodyEl) {
    // Render the line items table for this category only
    // Include sort and search functionality
  }
});
```

- [ ] **Step 3: Add a search box and sort controls inside the flyout**

The flyout body should include:
- A search input at the top (filters line items by vendor name or item description)
- Sort buttons: by cost (desc), by variance (desc), by vendor (alpha)
- The filtered/sorted line items table

- [ ] **Step 4: Test the budget panel**

Switch to CFO or Regional Director, click Budget. Should see category cards. Click one — flyout opens with that category's line items.

- [ ] **Step 5: Commit**

```bash
git add output/drhorton-demo/ui/panels/panel-variance.js
git commit -m "feat: refactor Budget panel to category cards with flyout drill-down"
```

---

## Chunk 4: Remaining Panel Integrations

### Task 7: Risk Panel — Flyout on Row Click

**Files:**
- Modify: `ui/panels/panel-concentration.js`

- [ ] **Step 1: Add row click handler that opens flyout**

When a risk table row is clicked, open the flyout with:
- Vendor detail (name, ID, score tier, concentration %)
- Concentration breakdown as a simple horizontal bar
- Alternative vendors section (fetch from `/rank` endpoint for that cost code)
- "What if unavailable" impact text

- [ ] **Step 2: Add sticky header + zebra striping to the table**

Add CSS classes to the table: `position: sticky; top: 0` on `<thead>`, alternating row background.

- [ ] **Step 3: Add pulsing animation for SOLE SOURCE rows**

```css
@keyframes sole-source-pulse {
  0%, 100% { background: #fef2f2; }
  50% { background: #fee2e2; }
}
```

- [ ] **Step 4: Commit**

```bash
git add output/drhorton-demo/ui/panels/panel-concentration.js output/drhorton-demo/ui/styles.css
git commit -m "feat: Risk panel flyout with vendor detail and sticky headers"
```

---

### Task 8: Geography Panel — Flyout on Region Click

**Files:**
- Modify: `ui/panels/panel-geo.js`

- [ ] **Step 1: Change region click from inline expansion to flyout**

When a region row is clicked, open the flyout with:
- States in this region (list with project counts)
- Divisions breakdown (mini table: division ID, project count, vendor count)
- Vendor coverage by category (small grid showing which categories have vendors in this region)

- [ ] **Step 2: Support nested drill-down (state → divisions)**

When clicking a state inside the flyout, use `window.Flyout.pushLevel()` to show division details for that state.

- [ ] **Step 3: Convert region rows to 2-column card grid**

Replace the current single-column list with a 2-column grid of region cards for better use of horizontal space.

- [ ] **Step 4: Commit**

```bash
git add output/drhorton-demo/ui/panels/panel-geo.js
git commit -m "feat: Geography panel region cards with flyout drill-down"
```

---

### Task 9: Vendors Panel — Flyout on Vendor Card Click

**Files:**
- Modify: `ui/panels/panel-vendors.js`

- [ ] **Step 1: Add click handler to Health Map vendor cards**

When a vendor card is clicked in the Health Map, open the flyout with:
- Full scorecard (cost/capacity/quality scores displayed as horizontal bars)
- Vendor metadata (tier, region, load status, project count)
- Categories served (list)
- Recent line items (fetch from `/fabric/vendors/{id}/items`)

- [ ] **Step 2: Commit**

```bash
git add output/drhorton-demo/ui/panels/panel-vendors.js
git commit -m "feat: Vendor Health Map flyout with full scorecard"
```

---

### Task 10: Home Panel — Clickable KPIs + Alert Flyout

**Files:**
- Modify: `ui/panels/panel-home.js`

- [ ] **Step 1: Make KPI cards navigate to relevant panels**

Each KPI card already has a "→" arrow. Wire up the click handlers:
- "Total Committed Spend" → navigate to Cost panel (`showPanel(4)`)
- "Top Savings" → navigate to Cost panel with that category pre-selected
- "Over-Budget Codes" → navigate to Budget panel (`showPanel(6)`)
- "Avg $/Sqft" → navigate to Cost panel

- [ ] **Step 2: Make alert items open flyout with detail**

When clicking a budget overrun alert, open the flyout with that cost code's budget detail.
When clicking a capacity alert, open the flyout with that vendor's scorecard.

- [ ] **Step 3: Fix empty right column on Regional Director home**

Make the live alerts and plan budget sections use a single-column layout when the right column would be empty, or fill it with a relevant widget.

- [ ] **Step 4: Commit**

```bash
git add output/drhorton-demo/ui/panels/panel-home.js
git commit -m "feat: Home panel clickable KPIs and alert flyouts"
```

---

## Chunk 5: Polish Pass

### Task 11: Topbar + Nav Visual Refinement

**Files:**
- Modify: `ui/styles.css`

- [ ] **Step 1: Update topbar gradient to use new navy**

Change the topbar gradient from `#001f5c → #003087 → #0040a8` to `#060d17 → #0A1628 → #1E3A5F` for the deeper, more sophisticated navy.

- [ ] **Step 2: Refine nav tab active indicator**

Make the active tab underline thicker (3px), add a subtle glow effect matching the persona color.

- [ ] **Step 3: Commit**

```bash
git add output/drhorton-demo/ui/styles.css
git commit -m "style: refine topbar and nav visual design"
```

---

### Task 12: Micro-interactions + Data Viz Polish

**Files:**
- Modify: `ui/styles.css`
- Modify: `ui/shared.js`

- [ ] **Step 1: Add count-up animation helper to shared.js**

```javascript
window.animateCount = function(el, target, duration) {
  duration = duration || 800;
  var start = 0;
  var startTime = null;
  function step(timestamp) {
    if (!startTime) startTime = timestamp;
    var progress = Math.min((timestamp - startTime) / duration, 1);
    var eased = 1 - Math.pow(1 - progress, 3); // ease-out cubic
    el.textContent = el.dataset.prefix + Math.round(start + (target - start) * eased).toLocaleString() + (el.dataset.suffix || '');
    if (progress < 1) requestAnimationFrame(step);
  }
  requestAnimationFrame(step);
};
```

- [ ] **Step 2: Add bar chart gradient fills**

Update bar chart CSS to use gradient fills with rounded caps:
```css
.bar-fill {
  height: 100%;
  border-radius: 4px;
  background: linear-gradient(90deg, var(--navy-mid), var(--blue));
  transition: width 0.3s ease;
}

.bar-fill--green {
  background: linear-gradient(90deg, #059669, #10B981);
}

.bar-fill--red {
  background: linear-gradient(90deg, #dc2626, #EF4444);
}
```

- [ ] **Step 3: Add table hover and zebra striping utilities**

```css
.table-striped tbody tr:nth-child(even) {
  background: var(--bg);
}

.table-hover tbody tr {
  transition: background 0.1s;
}

.table-hover tbody tr:hover {
  background: #eff6ff;
}

.table-sticky thead {
  position: sticky;
  top: 0;
  background: var(--surface);
  z-index: 1;
}
```

- [ ] **Step 4: Commit**

```bash
git add output/drhorton-demo/ui/styles.css output/drhorton-demo/ui/shared.js
git commit -m "style: micro-interactions, gradient bars, table polish"
```

---

### Task 13: Final Verification

- [ ] **Step 1: Test all personas**

Switch through all 4 personas (Purchasing Manager, Regional Director, CFO, All Views). Verify:
- Nav tabs render correctly
- Home panels show updated KPIs with clickable cards
- No console errors

- [ ] **Step 2: Test all flyout interactions**

For each panel, click a drill-down target and verify the flyout:
- Slides in smoothly
- Shows correct content
- Closes on Escape / X button / overlay click
- Returns focus to trigger element
- Main content compresses (on wide screen)

- [ ] **Step 3: Test responsive behavior**

Resize browser to < 1024px width. Verify:
- Container falls back to 1080px max
- Flyout becomes overlay drawer from bottom
- Overlay backdrop appears

- [ ] **Step 4: Test the Cost panel specifically**

Click every category bar in the Cost panel. Verify:
- Flyout opens with stats, vendors, line items
- Division table is collapsed by default
- Expanding division table works
- No excessive scrolling on the main page

- [ ] **Step 5: Commit any remaining fixes**

```bash
git add -A output/drhorton-demo/ui/
git commit -m "fix: final polish and edge case fixes for UI redesign"
```
