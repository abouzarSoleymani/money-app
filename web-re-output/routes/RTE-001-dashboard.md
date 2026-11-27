# Route Dossier: RTE-001 — Home / Financial Dashboard View

> **Route ID:** `RTE-001`  
> **Route Slug:** `dashboard`  
> **Canonical Target URL:** `https://rizkharj.com/app/?lang=fa`  
> **Status:** `ACTIVE` (Verified in Phase `WRE-2`)  
> **Linked Host Forms:** `FRM-001`  
> **Linked Business Rules:** `BR-001`  
> **Primary Ground Truth Evidence:** `EV-001` (HTML Shell), `EV-004` (Desktop 1440x900 PNG), `EV-005` (Tablet 768x1024 PNG), `EV-006` (Mobile 390x844 PNG), `EV-007` (Modal New Transaction PNG), `EV-008` (axe-core report)

---

## 1. Identity, URL Pattern, Auth & Preconditions

- **Canonical URL Pattern:** `/app/?lang=fa` (or `/app/?lang=en`)
- **Query Parameter Semantics:**
  - `lang`: Active locale code (`fa` for Persian RTL Shamsi, `en` for English LTR Gregorian).
  - Defaults to `fa` if unspecified. State switch occurs dynamically without full page reload.
- **SSR vs. CSR Execution Mode:** 100% Client-Side Rendered (CSR) Single-Page Application (PWA). App shell loads static HTML/CSS/JS; all financial datasets are read reactively from client IndexedDB.
- **SEO & Head Metadata:**
  - `<title>`: `ریزخرج | حسابداری شخصی و مدیریت مالی`
  - Meta description: Personal finance and expense tracking PWA.
  - Direction: `<html lang="fa" dir="rtl">` (in Persian) / `<html lang="en" dir="ltr">` (in English).
- **Authentication & Authorization Preconditions:**
  - `None (Anonymous Zero-Knowledge Local-First)`: The app requires zero remote credentials, cookies, or JWTs.
  - Optional local PIN/Biometric lock (`RTE-006`) gates access if configured by user in local storage.

---

## 2. Visual, Computed CSS, Shared Components & Figma Layout Spec

### 2.1 Multi-Viewport Visual Evidence
- **Desktop (1440x900):** Registered as `EV-004` (`web-re-output/evidence/screenshots/reference/RTE-001/desktop-1440.png`).
- **Tablet (768x1024):** Registered as `EV-005` (`web-re-output/evidence/screenshots/reference/RTE-001/tablet-768.png`).
- **Mobile (390x844):** Registered as `EV-006` (`web-re-output/evidence/screenshots/reference/RTE-001/mobile-390.png`).
- **Modal Dialog (New Transaction):** Registered as `EV-007` (`web-re-output/evidence/screenshots/reference/RTE-001/modal-new-transaction.png`).

### 2.2 Computed CSS Tokens & Design Palette
- **Background Color:** `#f8fafc` (Tailwind `slate-50` / light canvas)
- **Card Background:** `#ffffff` (`shadow-sm`, `border border-slate-200/80`, `rounded-2xl`)
- **Primary Color:** `#0284c7` (Tailwind `sky-600` / deep sky blue accent)
- **Expense Accent Color:** `#ef4444` (Tailwind `red-500` / bold coral red)
- **Income Accent Color:** `#10b981` (Tailwind `emerald-500` / vivid mint green)
- **Transfer Accent Color:** `#6366f1` (Tailwind `indigo-500` / royal blue)
- **Typography:**
  - Primary Persian Font: `Vazirmatn`, sans-serif (`400 regular`, `500 medium`, `700 bold`)
  - Numbers/Currency: Persian digits (`۰-۹`) formatted element-by-element with Persian commas (`٬`)
  - Letter spacing: Strictly `normal` / `0` (`tracking-normal`) across all Persian text to prevent cursive ligature breakage.
- **Logical Spacing & Padding:**
  - Outer Container: `max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6`
  - Card Gap: `gap-6` (Desktop 3-column summary cards, 1-column mobile stacked)

---

## 3. Responsive Behavior Matrix (Desktop / Tablet / Mobile)

| Viewport Class | Resolution | Layout Structure | Navigation & Floating Action | Horizontal Overflow |
| :--- | :--- | :--- | :--- | :--- |
| **Desktop** | `1440x900` (`ENV-001`) | 3-column top metrics cards (Income, Expense, Net Balance) + 2-column body (Monthly Trend Bar Chart + Recent Transactions List). | Full top navbar with direct menu items + Header CTA button (`ثبت تراکنش`). | `0 px` (asserted) |
| **Tablet** | `768x1024` (`ENV-002`) | 3 metrics cards wrap or scroll horizontally; body blocks stack into single vertical column. | Hamburger menu toggles slide-out drawer (`DRW-001`) + Bottom-right floating action button (FAB). | `0 px` (asserted) |
| **Mobile** | `390x844` (`ENV-003`) | 1-column full-width cards; summary card shows net balance hero with compact income/expense row below. | Bottom fixed navigation bar (4 tabs: Home, Transactions, Analytics, Settings) + Center elevated FAB. | `0 px` (asserted) |

---

## 4. Element Inventory (`ELM-XXX`)

| Element ID | Entity Kind | Selector / ARIA Role | Accessible Name (fa-IR) | Description |
| :--- | :--- | :--- | :--- | :--- |
| `ELM-001` | `INTERACTIVE` | `button[data-action="new-transaction"]` | `ثبت تراکنش جدید` | Floating action button (FAB) or Header CTA button opening `FRM-001`. |
| `ELM-002` | `INTERACTIVE` | `role="tablist"` | `نوع تراکنش (هزینه، درآمد، انتقال)` | 3-way segmented toggle switch inside `FRM-001`. |
| `ELM-003` | `INTERACTIVE` | `input[name="amount"]` | `مبلغ (تومان)` | Formatted integer currency input with Persian digit conversion and comma grouping. |
| `ELM-004` | `INTERACTIVE` | `button[data-action="prev-month"]`, `button[data-action="next-month"]` | `ماه قبل / ماه بعد` | Month navigation chevrons altering dashboard active Shamsi month. |

---

## 5. Exhaustive Interaction & State-Transition Table (`INT-XXX`)

| Interaction ID | Trigger | Element ID | Pre-State | Post-State / Transitions | Verified In | Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `INT-001` | `CLICK` | `ELM-001` | `STATE-001` | `STATE-002` (Modal dialog opens with focus trap) | `REC-001` (`EV-007`) | `VERIFIED_MATCH` |
| `INT-002` | `CLICK` | `ELM-002` | `STATE-002` | Tab switch between Expense / Income / Transfer; accent colors update | `REC-002` (`EV-007`) | `VERIFIED_MATCH` |
| `INT-003` | `CLICK` | `ELM-004` | `STATE-001` | Month title decrements/increments; summary metrics reload from IndexedDB | `REC-003` (`EV-004`) | `VERIFIED_MATCH` |
| `INT-004` | `FILL_INPUT` | `ELM-003` | `STATE-002` | Digits format with commas; verbal Persian conversion displays below | `REC-004` (`EV-007`) | `VERIFIED_MATCH` |

---

## 6. Deep Form & Conditional Dependency Spec (`FRM-001`)

- **Host Route:** `RTE-001`
- **Component File Spec:** Detailed specification documented in `web-re-output/forms/FRM-001-new-transaction.md`.
- **Form Modal Lifecycle:**
  1. Triggered via `INT-001` (`ELM-001`).
  2. Tabs allow selecting `EXPENSE` (default), `INCOME`, or `TRANSFER`.
  3. When `EXPENSE` or `INCOME`: displays Category selection grid (`CAT-XXX`) and Account selector (`ACC-XXX`).
  4. When `TRANSFER`: hides Category; displays `از حساب (Source Account)` and `به حساب (Destination Account)`.
  5. Validates non-zero integer amount (`BR-001`). Rejects 0 or negative values with inline error `مبلغ باید بزرگتر از صفر باشد`.

---

## 7. Business Logic (`BR-XXX`), WASM & Hot-Path Baselines

- **Business Rule `BR-001` (Zero-Loss Exact Integer Arithmetic):**
  - Currency storage: Always strictly integer Tomans in IndexedDB (`amount: 250000`). Never floating-point cents or decimals.
  - Exchange rate / Sub-unit calculation: If Rial conversion is required, `Toman = Rial / 10` using `Math.floor()` / BigInt to prevent roundoff errors.
  - Zero numeric tolerance permitted (`numeric_tolerance: null` / `rel: 0.0, abs: 0.0` in `verification_policy`).
- **Hot-Path Performance Baseline:**
  - Initial Dashboard Hydration: `< 350 ms` on modern mobile Chromium.
  - IndexedDB read & monthly aggregation query: `< 25 ms` for up to 5,000 transaction records.

---

## 8. Network (`API-XXX`) & Client Storage Binding

- **Remote Network Calls:** `0` (Zero REST/GraphQL APIs). The app functions 100% offline via Service Worker (`EV-003`).
- **Client Storage Binding:**
  - Engine: `IndexedDB` (`dbname: "rizkharj"`, version `7`).
  - Stores Accessed:
    - `transactions`: Indexed by `date`, `category_id`, `account_id`, `type`.
    - `accounts`: Financial accounts (e.g., پاسارگاد, سامان, نقد).
    - `categories`: Expense and Income categories with SVG icon keys and hex colors.
    - `meta`: App metadata and schema migration flags.
  - Persistence Durability: Data survives complete browser restart and page reload (`page.reload()`).

---

## 9. Accessibility (`axe-core`) & Keyboard Navigation Spec

- **Accessibility Baseline Report:** Registered as `EV-008` (`web-re-output/evidence/a11y/RTE-001-reference-axe.json`).
- **Axe Violations:** `0 Critical`, `0 Serious` violations.
- **Keyboard Navigation Order:**
  - `Tab`: Navigates Header/Brand -> Language Switch -> New Transaction CTA -> Month Selector -> Transaction List items.
  - In Modal (`STATE-002`): Focus is trapped within dialog; `Esc` closes dialog without mutating state and returns focus to `ELM-001`.
  - Directional Icons: Mirrored properly under `[dir="rtl"]` using logical CSS.

---

## 10. Route Acceptance Criteria (`AC-XXX`) & Unknowns (`UNK-XXX`)

- **`AC-001`:** Dashboard must display total Income, total Expense, and Net Balance for the selected Shamsi month in `fa-IR` locale with Persian digits.
- **`AC-002`:** Clicking `ELM-001` opens modal `FRM-001` with focus trap and `EXPENSE` tab selected by default.
- **`AC-003`:** Amount entered in `ELM-003` must format automatically with comma separators and display Persian verbal conversion below.
- **`AC-004`:** Switching to `en-US` locale must instantly switch direction to `dir="ltr"`, calendar to Gregorian, and numbers to Latin without losing unsaved form inputs.
- **Unknowns (`UNK-XXX`):** `0` unresolved blockers for `RTE-001`.

