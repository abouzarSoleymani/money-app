# Route Dossier: RTE-003 — Analytics, Trends & Cashflow Reports

> **Route ID:** `RTE-003`  
> **Route Slug:** `reports`  
> **Canonical Target URL:** `https://rizkharj.com/app/#/reports?lang=fa`  
> **Status:** `ACTIVE` (Verified in Phase `WRE-2`)  
> **Linked Business Rules:** `BR-001` (Integer Arithmetic), `BR-003` (Cashflow Aggregation & Category Share)  
> **Primary Ground Truth Evidence:** `EV-001` (HTML Shell), `EV-013` (Desktop 1440x900 PNG), `EV-014` (Tablet 768x1024 PNG), `EV-015` (Mobile 390x844 PNG), `EV-016` (axe-core report)

---

## 1. Identity, URL Pattern, Auth & Preconditions

- **Canonical URL Pattern:** `/app/#/reports?lang=fa` (or `/app/#/reports?lang=en`)
- **Query Parameter & State Semantics:**
  - `lang`: Active locale code (`fa` for Persian RTL Shamsi, `en` for English LTR Gregorian).
  - `range`: Report time window (`6_months`, `12_months`, `custom`).
  - `repview`: Display mode (`chart` for visual SVG/Canvas charts, `table` for numerical data table).
  - `repshare`: Share breakdown mode (`expense` for category expense share, `income` for category income share).
- **SSR vs. CSR Execution Mode:** 100% Client-Side Rendered (CSR) Single-Page Application (PWA). App aggregates all metrics directly in the browser from local client IndexedDB.
- **SEO & Head Metadata:**
  - `<title>`: `گزارش | ریزخرج`
  - Direction: `<html lang="fa" dir="rtl">` (in Persian) / `<html lang="en" dir="ltr">` (in English).
- **Authentication & Authorization Preconditions:**
  - `None (Anonymous Zero-Knowledge Local-First)`: The app requires zero remote credentials, tokens, or network roundtrips.

---

## 2. Visual, Computed CSS, Shared Components & Figma Layout Spec

### 2.1 Multi-Viewport Visual Evidence
- **Desktop (1440x900):** Registered as `EV-013` (`web-re-output/evidence/screenshots/reference/RTE-003/desktop-1440.png`).
- **Tablet (768x1024):** Registered as `EV-014` (`web-re-output/evidence/screenshots/reference/RTE-003/tablet-768.png`).
- **Mobile (390x844):** Registered as `EV-015` (`web-re-output/evidence/screenshots/reference/RTE-003/mobile-390.png`).
- **Accessibility Report:** Registered as `EV-016` (`web-re-output/evidence/a11y/RTE-003-reference-axe.json`).

### 2.2 Computed CSS Tokens & Design Palette
- **Background Color:** `#f8fafc` (Tailwind `slate-50`)
- **Card Background:** `#ffffff` (`shadow-sm`, `border border-slate-200/80`, `rounded-2xl`)
- **Chart Palette Tokens:**
  - Income Bar / Line: `#10b981` (Tailwind `emerald-500` / vibrant green)
  - Expense Bar / Line: `#ef4444` (Tailwind `red-500` / bold red)
  - Net Savings / Balance Line: `#0284c7` (Tailwind `sky-600` / primary blue)
  - Category Share Donut Segments: Dynamic palette matching category metadata (`#f59e0b`, `#8b5cf6`, `#ec4899`, `#14b8a6`, `#3b82f6`).
- **Control Buttons:**
  - Active Segment: `bg-sky-50 text-sky-700 border-sky-300 shadow-xs font-semibold rounded-xl`
  - Export PDF Button: `bg-slate-100 hover:bg-slate-200 text-slate-700 border border-slate-300 rounded-xl px-3 py-1.5 text-xs font-medium`
- **Typography:**
  - Persian Font: `Vazirmatn`, sans-serif (`tracking-normal`, `letter-spacing: 0`)
  - Numbers/Percentages: Localized Persian numerals (`۰-۹`) and Persian percent symbols (`٪`).

---

## 3. Responsive Behavior Matrix (Desktop / Tablet / Mobile)

| Viewport Class | Resolution | Layout Structure | Charts & Tables Presentation | Horizontal Overflow |
| :--- | :--- | :--- | :--- | :--- |
| **Desktop** | `1440x900` (`ENV-001`) | 2-column analytics grid: Left column features Monthly Cashflow Bar Chart and Category Share Donut; Right column presents Month-over-Month Comparisons, End-of-Month Forecast, and Net Worth Trend. | Full width charts with responsive SVG scaling; hover tooltips display exact daily/monthly breakdown. | `0 px` (asserted) |
| **Tablet** | `768x1024` (`ENV-002`) | Stacked single-column layout: Time range chips scroll horizontally; charts adapt width to 720px container. | Donut chart legend stacks underneath chart ring; comparison cards display side-by-side. | `0 px` (asserted) |
| **Mobile** | `390x844` (`ENV-003`) | Compact vertical card list: Header displays Range toggle and Chart/Table toggle buttons. | Charts render in simplified aspect ratio; tapping a slice reveals a bottom summary badge. Bottom nav remains visible. | `0 px` (asserted) |

---

## 4. Element Inventory (`ELM-XXX`)

| Element ID | Entity Kind | Selector / ARIA Role | Accessible Name (fa-IR) | Description |
| :--- | :--- | :--- | :--- | :--- |
| `ELM-008` | `INTERACTIVE` | `div[role="radiogroup"][data-action="range"]` | `بازه‌ی زمانی گزارش (۶ ماه اخیر، ۱۲ ماه اخیر، بازه‌ی دلخواه)` | Segmented radio group selecting report aggregation window. |
| `ELM-009` | `INTERACTIVE` | `button[data-action="repview"]` | `حالت نمایش (نمودار / جدول)` | 2-way toggle switch switching between graphical charts and tabular summary. |
| `ELM-010` | `INTERACTIVE` | `div[role="radiogroup"][data-action="repshare"]` | `سهم دسته‌ها (هزینه / درآمد)` | Toggle control switching category breakdown between expenses and income. |
| `ELM-011` | `INTERACTIVE` | `button[data-action="export-pdf"]` | `خروجی PDF` | Action button generating and downloading client-side PDF summary. |

---

## 5. Exhaustive Interaction & State-Transition Table (`INT-XXX`)

| Interaction ID | Trigger | Element ID | Pre-State | Post-State / Transitions | Verified In | Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `INT-008` | `CLICK` | `ELM-008` | `STATE-005` | Active range switches to 12 months; charts re-render with 12 monthly data bars | `REC-008` (`EV-013`) | `VERIFIED_MATCH` |
| `INT-009` | `CLICK` | `ELM-009` | `STATE-005` | `STATE-006` (View switches to tabular data representation) | `REC-009` (`EV-013`) | `VERIFIED_MATCH` |
| `INT-010` | `CLICK` | `ELM-010` | `STATE-005` | Donut chart and legend switch to display Income categories | `REC-010` (`EV-013`) | `VERIFIED_MATCH` |

---

## 6. Deep Form & Analytics Filter Specification

- **Host Route:** `RTE-003`
- **Range Aggregation Contract:**
  - `6_months`: Analyzes transactions from 6 previous Shamsi months up to current month.
  - `12_months`: Analyzes transactions from 12 previous Shamsi months.
  - `custom`: Opens Shamsi DateRange picker modal (`AppCalendarAdapter`) to select arbitrary Start Date and End Date.
- **Export Contract:**
  - Client-side PDF generation using local HTML2Canvas/jsPDF bundling; zero remote network traffic.

---

## 7. Business Logic (`BR-XXX`), WASM & Hot-Path Baselines

- **Business Rule `BR-003` (Cashflow Aggregation & Category Share Percentage):**
  - Formula for Category Share:
    $$\text{Percentage} = \text{round}\left(\frac{\text{Category Expense}}{\text{Total Expense}} \times 100\right)$$
  - Safeguard: If $\text{Total Expense} = 0$, returns `0%` and displays empty state message (`این ماه هزینه‌ای ثبت نشده`).
  - Month-over-Month Change Percentage:
    $$\Delta\% = \frac{\text{Current Month} - \text{Previous Month}}{\text{Previous Month}} \times 100$$
    If Previous Month is zero, displays `برای مقایسه، ماه قبل باید هزینه داشته باشد`.
- **Business Rule `BR-001` (Zero-Loss Exact Arithmetic):**
  - Aggregated monthly totals are computed by summing integer Toman amounts from IndexedDB.
- **Hot-Path Performance Baseline:**
  - Client-side data aggregation across 5,000 transaction records: `< 40 ms`.
  - SVG Chart Re-render: `< 15 ms`.

---

## 8. Network (`API-XXX`) & Client Storage Binding

- **Remote Network Calls:** `0` (Zero REST/GraphQL calls). 100% offline-first PWA operation.
- **Client Storage Binding:**
  - Engine: `IndexedDB` (`dbname: "rizkharj"`).
  - Stores Accessed:
    - `transactions`: Queried by date range and aggregated into monthly buckets.
    - `categories`: Metadata joined to display category names, icons, and colors in chart legends.
    - `accounts`: Queried to compute account-by-account ending balance trends.

---

## 9. Accessibility (`axe-core`) & Keyboard Navigation Spec

- **Accessibility Baseline Report:** Registered as `EV-016` (`web-re-output/evidence/a11y/RTE-003-reference-axe.json`).
- **Axe Violations:** `0 Critical`, `0 Serious` violations.
- **Keyboard Navigation Order:**
  - `Tab`: Navigates Range Selector -> View Toggle -> Share Toggle -> PDF Export -> Interactive Chart Legend elements.
  - Accessible Table Alternative (`STATE-006`): Screen readers receive accessible HTML `<table>` with column headers `<th>` for Month, Income, Expense, and Net Balance when table view is active.

---

## 10. Route Acceptance Criteria (`AC-XXX`) & Unknowns (`UNK-XXX`)

- **`AC-008`:** Monthly Cashflow Chart must render accurate Income and Expense bars for the selected 6-month or 12-month window with localized Persian numerals.
- **`AC-009`:** Category Share Donut Chart must calculate correct integer percentages totaling 100% per `BR-003` and handle zero-expense months gracefully without throwing NaN or division-by-zero errors.
- **`AC-010`:** Toggling view presentation via `ELM-009` must switch instantly between SVG chart graphics and accessible data table representation without full page reload.
- **Unknowns (`UNK-XXX`):** `0` unresolved blockers for `RTE-003`.

