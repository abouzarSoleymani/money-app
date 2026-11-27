# Route Dossier: RTE-005 — First-Time User Onboarding & Currency/Calendar Initialization

> **Route ID:** `RTE-005`  
> **Route Slug:** `onboarding`  
> **Canonical Target URL:** `https://rizkharj.com/app/#/onboarding?lang=fa`  
> **Status:** `ACTIVE` (Verified in Phase `WRE-2`)  
> **Linked Host Forms:** N/A (Modal Preference Dialog & Interactive Tour Overlay)  
> **Linked Business Rules:** `BR-004` (First-Time Initialization, Default Currency and Calendar Locale Binding)  
> **Primary Ground Truth Evidence:** `EV-001` (HTML Shell), `EV-022` (Desktop 1440x900 PNG), `EV-023` (Tablet 768x1024 PNG), `EV-024` (Mobile 390x844 PNG), `EV-025` (axe-core report)

---

## 1. Identity, URL Pattern, Auth & Preconditions

- **Canonical URL Pattern:** `/app/#/onboarding?lang=fa` (or root shell interceptor `#onboard` upon empty localStorage / initial IndexedDB setup)
- **Query Parameter & Sub-Route Semantics:**
  - `lang`: Active locale code (`fa` for Persian RTL, `en` for English LTR).
  - Sub-views managed via client overlay states:
    - `STATE-009`: Welcome dialog overlay prompting language, base currency (Toman / Rial / USD), and calendar format (Shamsi / Gregorian).
    - `STATE-010`: Guided 8-step interactive spotlight tour highlighting header balance, transaction creation button, calendar switcher, and analytics.
- **SSR vs. CSR Execution Mode:** 100% Client-Side Rendered (CSR) Single-Page Application (PWA). Triggered automatically when `localStorage.getItem("rk_onboarded")` is absent or falsy.
- **SEO & Head Metadata:**
  - `<title>`: `شروع به کار | ریزخرج`
  - Direction: `<html lang="fa" dir="rtl">` (in Persian) / `<html lang="en" dir="ltr">` (in English).
- **Authentication & Authorization Preconditions:**
  - `None (Anonymous Zero-Knowledge Local-First)`: No server-side registration or authentication required.

---

## 2. Visual, Computed CSS, Shared Components & Figma Layout Spec

### 2.1 Multi-Viewport Visual Evidence
- **Desktop (1440x900):** Registered as `EV-022` (`web-re-output/evidence/screenshots/reference/RTE-005/desktop-1440.png`).
- **Tablet (768x1024):** Registered as `EV-023` (`web-re-output/evidence/screenshots/reference/RTE-005/tablet-768.png`).
- **Mobile (390x844):** Registered as `EV-024` (`web-re-output/evidence/screenshots/reference/RTE-005/mobile-390.png`).
- **Accessibility Report:** Registered as `EV-025` (`web-re-output/evidence/a11y/RTE-005-reference-axe.json`).

### 2.2 Computed CSS Tokens & Design Palette
- **Overlay Backdrop:** `fixed inset-0 bg-slate-950/60 backdrop-blur-sm z-50 flex items-center justify-center p-4`
- **Welcome Modal Card:** `bg-white rounded-3xl shadow-2xl max-w-lg w-full p-8 border border-slate-100 flex flex-col gap-6`
- **Language / Currency Option Radios:**
  - Unchecked: `flex items-center gap-3 p-3.5 rounded-2xl border border-slate-200 cursor-pointer hover:border-sky-300 hover:bg-sky-50/50 transition-all`
  - Checked (`aria-checked="true"`): `border-sky-600 bg-sky-50 ring-2 ring-sky-500/20 text-sky-900 font-medium`
- **Action Buttons (`#ob-start`, `#tour-next`):**
  - Primary: `w-full py-3.5 px-6 rounded-2xl bg-sky-600 hover:bg-sky-700 text-white font-semibold shadow-lg shadow-sky-600/25 transition-all text-sm`
  - Secondary / Skip: `py-2 px-4 rounded-xl text-slate-400 hover:text-slate-600 font-medium text-xs`
- **Typography:**
  - Persian Font: `Vazirmatn`, sans-serif (`tracking-normal`, `letter-spacing: 0`)
  - Numbers: Localized Persian digits (`۰-۹`) for Shamsi calendar preview.

---

## 3. Responsive Behavior Matrix (Desktop / Tablet / Mobile)

| Viewport Class | Resolution | Layout Structure | Overlay & Modal Placement | Horizontal Overflow |
| :--- | :--- | :--- | :--- | :--- |
| **Desktop** | `1440x900` (`ENV-001`) | Centered modal dialog (`max-w-lg`) with 2-column option selector chips. Spotlight tour highlights elements with floating tooltips. | Centered with smooth entrance scale transition (`scale-100 opacity-100`). | `0 px` (asserted) |
| **Tablet** | `768x1024` (`ENV-002`) | Centered card with comfortable padding (`p-6`). | Centered card; tour tooltips adjust positioning to avoid clipping viewport edges. | `0 px` (asserted) |
| **Mobile** | `390x844` (`ENV-003`) | Bottom-anchored or full-screen modal with stacked vertical option selectors. | Bottom sheet or full-height container with thumb-accessible start button. | `0 px` (asserted) |

---

## 4. Element Inventory (`ELM-XXX`)

| Element ID | Entity Kind | Selector / ARIA Role | Accessible Name (fa-IR) | Description |
| :--- | :--- | :--- | :--- | :--- |
| `ELM-016` | `INTERACTIVE` | `button#ob-start` | `شروع استفاده از برنامه` | Action button initializing default stores and completing welcome setup. |
| `ELM-017` | `INTERACTIVE` | `button#tour-next` | `مرحله بعد / رد کردن آموزش` | Action button advancing or dismissing the 8-step interactive tour. |

---

## 5. Exhaustive Interaction & State-Transition Table (`INT-XXX`)

| Interaction ID | Trigger | Element ID | Pre-State | Post-State / Transitions | Verified In | Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `INT-016` | `CLICK` | `ELM-016` | `STATE-009` | `STATE-010`: Initializes default accounts, categories, and calendar metadata; opens interactive tour. | `REC-016` (`EV-022`) | `VERIFIED_MATCH` |
| `INT-017` | `CLICK` | `ELM-017` | `STATE-010` | Advances to next tour step or sets `rk_onboarded = "1"` dismissing overlay to `STATE-001`. | `REC-017` (`EV-022`) | `VERIFIED_MATCH` |

---

## 6. Deep Form & Setup Specification

- **Host Route:** `RTE-005`
- **Configuration Fields:**
  - `language`: `fa` (Persian RTL) or `en` (English LTR).
  - `currency`: `TOMAN` (default for `fa`), `RIAL`, `USD`, `EUR`.
  - `calendar`: `JALALI` (default for `fa`), `GREGORIAN`.
  - `initial_accounts`: Generates default cash wallet and primary bank account upon completion.
  - `initial_categories`: Pre-populates 34 default categorized expense and income buckets.

---

## 7. Business Logic (`BR-XXX`), WASM & Hot-Path Baselines

- **Business Rule `BR-004` (First-Time Initialization & Regional Locale Binding):**
  - Upon completion of `INT-016`, the app verifies and binds:
    - If `language === "fa"`: `currency = "TOMAN"`, `calendar = "JALALI"`, `dir = "rtl"`.
    - If `language === "en"`: `currency = "USD"`, `calendar = "GREGORIAN"`, `dir = "ltr"`.
  - Stores initialization flag `rk_onboarded = "1"` in `localStorage`.
- **Hot-Path Performance Baseline:**
  - Initial IndexedDB schema seeding (4 stores, 36 records): `< 45 ms`.

---

## 8. Network (`API-XXX`) & Client Storage Binding

- **Remote Network Calls:** `0` (Zero remote roundtrips).
- **Client Storage Binding:**
  - `localStorage`: `rk_onboarded`, `rk_locale`, `rk_theme`.
  - `IndexedDB`: `meta` store populated with `{ id: "config", currency: "TOMAN", calendar: "JALALI", created_at: Date.now() }`.

---

## 9. Accessibility (`axe-core`) & Keyboard Navigation Spec

- **Accessibility Baseline Report:** Registered as `EV-025` (`web-re-output/evidence/a11y/RTE-005-reference-axe.json`).
- **Axe Violations:** `0 Critical`, `0 Serious` violations.
- **Keyboard Navigation Order:**
  - `Tab`: Cycles through language radios, currency selectors, and `#ob-start` button.
  - `Esc`: Does not dismiss welcome modal if required setup is pending; `Enter` activates selected configuration.

---

## 10. Route Acceptance Criteria (`AC-XXX`) & Unknowns (`UNK-XXX`)

- **`AC-014`:** When the app is launched in an uninitialized environment, the onboarding modal must appear and prevent background interaction until completed.
- **`AC-015`:** Selecting Persian (`fa`) must configure default currency to Toman and calendar to Jalali with zero manual adjustment required.
- **Unknowns (`UNK-XXX`):** `0` unresolved blockers for `RTE-005`.

