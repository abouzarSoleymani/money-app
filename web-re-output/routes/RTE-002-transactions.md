# Route Dossier: RTE-002 — Monthly Transactions List & Solar Calendar Grid

> **Route ID:** `RTE-002`  
> **Route Slug:** `transactions`  
> **Canonical Target URL:** `https://rizkharj.com/app/#/tx?lang=fa`  
> **Status:** `ACTIVE` (Verified in Phase `WRE-2`)  
> **Linked Business Rules:** `BR-001` (Integer Arithmetic), `BR-002` (Jalali Calendar Logic)  
> **Primary Ground Truth Evidence:** `EV-001` (HTML Shell), `EV-009` (Desktop 1440x900 PNG), `EV-010` (Tablet 768x1024 PNG), `EV-011` (Mobile 390x844 PNG), `EV-012` (axe-core report)

---

## 1. Identity, URL Pattern, Auth & Preconditions

- **Canonical URL Pattern:** `/app/#/tx?lang=fa` (or `/app/#/tx?lang=en`)
- **Query Parameter & Hash Semantics:**
  - `lang`: Active locale code (`fa` for Persian RTL Shamsi, `en` for English LTR Gregorian).
  - `txtype`: Active filter (`all`, `expense`, `income`, `transfer`, `debt`).
  - `txview`: View mode toggle (`list` for linear chronologic list, `calendar` for 7-column month grid).
  - `month`: Current Shamsi month identifier formatted as `YYYY-MM` (e.g., `1405-08`).
- **SSR vs. CSR Execution Mode:** 100% Client-Side Rendered (CSR) Single-Page Application (PWA). App shell loads locally cached scripts; records are pulled directly from client IndexedDB.
- **SEO & Head Metadata:**
  - `<title>`: `تراکنش‌ها | ریزخرج`
  - Direction: `<html lang="fa" dir="rtl">` (in Persian) / `<html lang="en" dir="ltr">` (in English).
- **Authentication & Authorization Preconditions:**
  - `None (Anonymous Zero-Knowledge Local-First)`: The app requires zero remote credentials, tokens, or network roundtrips.

---

## 2. Visual, Computed CSS, Shared Components & Figma Layout Spec

### 2.1 Multi-Viewport Visual Evidence
- **Desktop (1440x900):** Registered as `EV-009` (`web-re-output/evidence/screenshots/reference/RTE-002/desktop-1440.png`).
- **Tablet (768x1024):** Registered as `EV-010` (`web-re-output/evidence/screenshots/reference/RTE-002/tablet-768.png`).
- **Mobile (390x844):** Registered as `EV-011` (`web-re-output/evidence/screenshots/reference/RTE-002/mobile-390.png`).
- **Accessibility Report:** Registered as `EV-012` (`web-re-output/evidence/a11y/RTE-002-reference-axe.json`).

### 2.2 Computed CSS Tokens & Design Palette
- **Background Color:** `#f8fafc` (Tailwind `slate-50`)
- **Card Background:** `#ffffff` (`shadow-sm`, `border border-slate-200/80`, `rounded-2xl`)
- **Filter Chip Tokens:**
  - Inactive Chip: `bg-slate-100 text-slate-600 hover:bg-slate-200 border border-transparent rounded-full px-3 py-1 text-sm font-medium`
  - Active Chip: `bg-sky-50 text-sky-700 border-sky-300 shadow-xs font-semibold`
- **Solar Calendar Grid Tokens:**
  - Grid Container: `grid grid-cols-7 gap-1 text-center select-none`
  - Weekday Header: `text-xs font-medium text-slate-400 py-1` (ش، ی، د، س، چ، پ، ج)
  - Active Day Cell: `aspect-square flex flex-col items-center justify-between p-1 rounded-xl transition-all cursor-pointer`
  - Day Number: `text-sm font-semibold` (Persian digits)
  - Expense Indicator: Red dot `#ef4444` or small red sum text
  - Income Indicator: Green dot `#10b981` or small green sum text
  - Today Cell: `ring-2 ring-sky-500 font-bold bg-sky-50/50`
  - Selected Day Cell: `bg-sky-600 text-white shadow-md`
- **Typography:**
  - Persian Font: `Vazirmatn`, sans-serif (`tracking-normal`, `letter-spacing: 0`)
  - Digits: Strictly localized Persian numerals (`۰-۹`) and Persian currency formatting.

---

## 3. Responsive Behavior Matrix (Desktop / Tablet / Mobile)

| Viewport Class | Resolution | Layout Structure | Calendar / List Presentation | Horizontal Overflow |
| :--- | :--- | :--- | :--- | :--- |
| **Desktop** | `1440x900` (`ENV-001`) | Two-column split or stacked layout: Top Month Selector & Type Filters (`ELM-005`), View Mode Toggle (`ELM-006`), followed by 7-column Calendar Grid alongside the day's itemized transaction list. | Full width calendar grid with visible daily sums in Toman; hover tooltips on each day cell. | `0 px` (asserted) |
| **Tablet** | `768x1024` (`ENV-002`) | Filter chips scroll horizontally without wrapping; Calendar grid fits neatly across 768px width. | Compact calendar cells; tapping a cell expands daily transactions in an inline bottom drawer. | `0 px` (asserted) |
| **Mobile** | `390x844` (`ENV-003`) | Single vertical column. Header shows sticky month navigator with chevrons. View toggle button (`ELM-006`) allows switching between full List view and Calendar Month view. | In Calendar mode, day cells are minimal with dot indicators; selected day details display in a swipeable bottom sheet. Bottom nav remains visible. | `0 px` (asserted) |

---

## 4. Element Inventory (`ELM-XXX`)

| Element ID | Entity Kind | Selector / ARIA Role | Accessible Name (fa-IR) | Description |
| :--- | :--- | :--- | :--- | :--- |
| `ELM-005` | `INTERACTIVE` | `div[role="group"][data-action="txtype"]` | `فیلتر نوع تراکنش (همه، هزینه، درآمد، انتقال، قرض)` | Segmented filter chips bar filtering displayed records by type. |
| `ELM-006` | `INTERACTIVE` | `button[data-action="txview"]` | `نمایش فهرست / تقویم` | 2-way toggle switch switching between chronologic list and solar calendar grid. |
| `ELM-007` | `INTERACTIVE` | `button[role="gridcell"][data-day]` | `روز [X] [ماه]` | Individual day cell in the 7-column solar calendar month grid. |
| `ELM-008` | `INFORMATIONAL` | `div[data-role="month-summary"]` | `خلاصه تراکنش‌های ماه` | Monthly totals badge displaying net monthly expense and income. |

---

## 5. Exhaustive Interaction & State-Transition Table (`INT-XXX`)

| Interaction ID | Trigger | Element ID | Pre-State | Post-State / Transitions | Verified In | Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `INT-005` | `CLICK` | `ELM-005` | `STATE-003` | Filter chip highlights; transaction rows filter in-place | `REC-005` (`EV-009`) | `VERIFIED_MATCH` |
| `INT-006` | `CLICK` | `ELM-006` | `STATE-003` | `STATE-004` (View switches to 7-column Solar Calendar grid) | `REC-006` (`EV-009`) | `VERIFIED_MATCH` |
| `INT-007` | `CLICK` | `ELM-007` | `STATE-004` | Selected day highlights; daily transactions breakdown drawer opens | `REC-007` (`EV-009`) | `VERIFIED_MATCH` |

---

## 6. Deep Form & Filter Specification

- **Host Route:** `RTE-002`
- **Filter Bar Contract:**
  - Filter chips allow instant client-side filtering without reloading:
    - `همه (All)`: Displays all transaction records for the active month.
    - `هزینه (Expense)`: Displays only records with `type == "EXPENSE"`.
    - `درآمد (Income)`: Displays only records with `type == "INCOME"`.
    - `انتقال (Transfer)`: Displays only records with `type == "TRANSFER"`.
    - `قرض (Debt)`: Displays only records with `type == "DEBT"`.
- **Month Picker Contract:**
  - Chevrons trigger decrement/increment of active Shamsi month.
  - Clicking month title triggers full Shamsi year/month selector modal.

---

## 7. Business Logic (`BR-XXX`), WASM & Hot-Path Baselines

- **Business Rule `BR-002` (Solar Hijri / Shamsi Calendar Calculations):**
  - First 6 months (Farvardin to Shahrivar): exactly 31 days.
  - Next 5 months (Mehr to Bahman): exactly 30 days.
  - 12th month (Esfand): 29 days in normal years; 30 days in leap (کبیسه) years.
  - Week start: Strictly Saturday (`شنبه`) in `fa-IR` RTL locale; week end is Friday (`جمعه`).
- **Business Rule `BR-001` (Zero-Loss Exact Arithmetic):**
  - Daily aggregated sums computed using pure integer additions.
  - Zero tolerance permitted (`numeric_tolerance: null` in `verification_policy`).
- **Hot-Path Performance Baseline:**
  - Calendar Grid Render: `< 15 ms` for 31 days on standard mobile devices.
  - Filter Toggle Transition: `< 10 ms` client-side re-render.

---

## 8. Network (`API-XXX`) & Client Storage Binding

- **Remote Network Calls:** `0` (Zero REST/GraphQL calls). 100% offline-first PWA operation.
- **Client Storage Binding:**
  - Engine: `IndexedDB` (`dbname: "rizkharj"`, store: `transactions`).
  - Read query: `IDBKeyRange.bound(startOfMonthISO, endOfMonthISO)` filtered by transaction `type`.
  - Durability: Full persistence across reload and offline sessions.

---

## 9. Accessibility (`axe-core`) & Keyboard Navigation Spec

- **Accessibility Baseline Report:** Registered as `EV-012` (`web-re-output/evidence/a11y/RTE-002-reference-axe.json`).
- **Axe Violations:** `0 Critical`, `0 Serious` violations.
- **Keyboard Navigation Order:**
  - `Tab`: Navigates Filter Chips -> View Toggle Switch -> Calendar Month Chevrons -> Calendar Grid.
  - Arrow Keys in Grid (`role="grid"`):
    - `ArrowRight` (in RTL): Moves to previous day (Saturday -> Sunday).
    - `ArrowLeft` (in RTL): Moves to next day.
    - `ArrowDown`: Moves to same weekday in next week (+7 days).
    - `ArrowUp`: Moves to same weekday in previous week (-7 days).
    - `Enter` / `Space`: Selects the focused day cell.

---

## 10. Route Acceptance Criteria (`AC-XXX`) & Unknowns (`UNK-XXX`)

- **`AC-005`:** Solar Calendar Grid must display 7 columns starting with Saturday (`شنبه`) in `fa-IR` locale with exact days count per Shamsi month (30 days for Aban, 31 for Farvardin-Shahrivar, 29/30 for Esfand).
- **`AC-006`:** Selecting a filter chip (`ELM-005`) must update both the calendar day indicators and the transactions list reactively without full page reload.
- **`AC-007`:** Switching to `en-US` locale must instantly switch calendar grid to Gregorian calendar with Sunday week start and Latin numerals.
- **Unknowns (`UNK-XXX`):** `0` unresolved blockers for `RTE-002`.

