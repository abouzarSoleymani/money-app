# Route Dossier: RTE-004 — Settings, Accounts, Currencies & Backup Center

> **Route ID:** `RTE-004`  
> **Route Slug:** `settings`  
> **Canonical Target URL:** `https://rizkharj.com/app/#/settings?lang=fa`  
> **Status:** `ACTIVE` (Verified in Phase `WRE-2`)  
> **Linked Host Forms:** `FRM-002` (Add Account), `FRM-003` (Add Category)  
> **Linked Business Rules:** `BR-001` (Integer Arithmetic), `DEC-002` (Web Crypto Local Backup Encryption)  
> **Primary Ground Truth Evidence:** `EV-001` (HTML Shell), `EV-017` (Desktop 1440x900 PNG), `EV-018` (Tablet 768x1024 PNG), `EV-019` (Mobile 390x844 PNG), `EV-020` (Modal Add Account PNG), `EV-021` (axe-core report)

---

## 1. Identity, URL Pattern, Auth & Preconditions

- **Canonical URL Pattern:** `/app/#/settings?lang=fa` (or `/app/#/settings?lang=en`)
- **Query Parameter & Sub-Route Semantics:**
  - `lang`: Active locale code (`fa` for Persian RTL, `en` for English LTR).
  - Sub-views managed via client state / hash navigation:
    - `/settings/general`: Base currency, Shamsi/Gregorian calendar, language.
    - `/settings/accounts`: Bank accounts, cash wallets, credit cards (`FRM-002`).
    - `/settings/categories`: Expense & Income categories with SVG icons (`FRM-003`).
    - `/settings/security`: Local PIN and biometric device lock configuration (`RTE-006`).
    - `/settings/backup`: Local JSON and encrypted backup export/import center (`DEC-002`).
- **SSR vs. CSR Execution Mode:** 100% Client-Side Rendered (CSR) Single-Page Application (PWA). All configuration state is stored in client IndexedDB (`meta` store) and localStorage.
- **SEO & Head Metadata:**
  - `<title>`: `تنظیمات | ریزخرج`
  - Direction: `<html lang="fa" dir="rtl">` (in Persian) / `<html lang="en" dir="ltr">` (in English).
- **Authentication & Authorization Preconditions:**
  - `None (Anonymous Zero-Knowledge Local-First)`: The app requires zero remote credentials, tokens, or network roundtrips.

---

## 2. Visual, Computed CSS, Shared Components & Figma Layout Spec

### 2.1 Multi-Viewport Visual Evidence
- **Desktop (1440x900):** Registered as `EV-017` (`web-re-output/evidence/screenshots/reference/RTE-004/desktop-1440.png`).
- **Tablet (768x1024):** Registered as `EV-018` (`web-re-output/evidence/screenshots/reference/RTE-004/tablet-768.png`).
- **Mobile (390x844):** Registered as `EV-019` (`web-re-output/evidence/screenshots/reference/RTE-004/mobile-390.png`).
- **Modal Add Account (1440x900):** Registered as `EV-020` (`web-re-output/evidence/screenshots/reference/RTE-004/modal-add-account.png`).
- **Accessibility Report:** Registered as `EV-021` (`web-re-output/evidence/a11y/RTE-004-reference-axe.json`).

### 2.2 Computed CSS Tokens & Design Palette
- **Background Color:** `#f8fafc` (Tailwind `slate-50`)
- **Card / Row Background:** `#ffffff` (`shadow-sm`, `border border-slate-200/80`, `rounded-2xl`)
- **Menu Row Item Tokens:**
  - Container: `flex items-center justify-between p-4 hover:bg-slate-50 cursor-pointer transition-colors border-b last:border-b-0 border-slate-100`
  - Row Title: `text-sm font-semibold text-slate-800`
  - Row Subtitle / Value Badge: `text-xs font-medium text-slate-400 bg-slate-100 px-2 py-0.5 rounded-full`
  - Chevron Icon: `w-5 h-5 text-slate-400 rtl:scale-x-[-1]` (directional chevron mirrored in RTL)
- **Modal Dialog Tokens (`FRM-002`):**
  - Backdrop: `fixed inset-0 bg-black/40 backdrop-blur-xs z-50 flex items-center justify-center p-4`
  - Dialog Window: `bg-white rounded-3xl shadow-2xl max-w-md w-full p-6`
  - Account Type Chip: `px-3 py-1.5 rounded-full text-xs font-medium border border-slate-200 text-slate-600 hover:border-sky-300 hover:bg-sky-50 aria-pressed:bg-sky-600 aria-pressed:text-white aria-pressed:border-sky-600`
- **Typography:**
  - Persian Font: `Vazirmatn`, sans-serif (`tracking-normal`, `letter-spacing: 0`)
  - Numbers: Localized Persian numerals (`۰-۹`) and Persian currency formatting.

---

## 3. Responsive Behavior Matrix (Desktop / Tablet / Mobile)

| Viewport Class | Resolution | Layout Structure | Navigation & Sub-views | Horizontal Overflow |
| :--- | :--- | :--- | :--- | :--- |
| **Desktop** | `1440x900` (`ENV-001`) | 2-column settings workspace: Left column features vertical list of settings categories (General, Accounts, Categories, Security, Backup); Right column renders the active management sub-panel. | Clicking an item highlights active menu row and transitions the right workspace panel in-place. | `0 px` (asserted) |
| **Tablet** | `768x1024` (`ENV-002`) | Full width grouped list cards with rounded corners. | Tapping a row pushes the sub-panel onto the navigation stack with a slide transition and top Back button. | `0 px` (asserted) |
| **Mobile** | `390x844` (`ENV-003`) | Single vertical list of grouped action items. | Full-screen push navigation with top app bar and Back chevron; modal dialogs render as bottom sheet or center card. Bottom nav remains visible. | `0 px` (asserted) |

---

## 4. Element Inventory (`ELM-XXX`)

| Element ID | Entity Kind | Selector / ARIA Role | Accessible Name (fa-IR) | Description |
| :--- | :--- | :--- | :--- | :--- |
| `ELM-011` | `INTERACTIVE` | `div[data-action="spush"][data-target="accounts"]` | `حساب‌ها و بودجه` | Navigation row opening financial accounts management view. |
| `ELM-012` | `INTERACTIVE` | `div[data-action="spush"][data-target="categories"]` | `دسته‌ها، افراد و اهداف` | Navigation row opening categories and budget goals management view. |
| `ELM-013` | `INTERACTIVE` | `button[data-action="acc-add"]` | `افزودن حساب` | Action button triggering `FRM-002` modal dialog. |
| `ELM-014` | `INTERACTIVE` | `input[name="ae-name"]` | `نام حساب` | Text input field for account name (e.g. پاسارگاد). |
| `ELM-015` | `INTERACTIVE` | `div[data-action="spush"][data-target="backup"]` | `داده‌ها و پشتیبان` | Navigation row opening backup export, import, and reset center. |

---

## 5. Exhaustive Interaction & State-Transition Table (`INT-XXX`)

| Interaction ID | Trigger | Element ID | Pre-State | Post-State / Transitions | Verified In | Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `INT-011` | `CLICK` | `ELM-011` | `STATE-007` | Accounts list sub-panel opens displaying current accounts and Add Account button | `REC-011` (`EV-017`) | `VERIFIED_MATCH` |
| `INT-012` | `CLICK` | `ELM-013` | `STATE-007` | `STATE-008` (`FRM-002` modal dialog opens with focus trap) | `REC-012` (`EV-020`) | `VERIFIED_MATCH` |
| `INT-013` | `CLICK` | `ELM-013` | `STATE-008` | Bank Account chip highlighted; form sets `type = "BANK"` | `REC-013` (`EV-020`) | `VERIFIED_MATCH` |
| `INT-014` | `FILL_INPUT` | `ELM-014` | `STATE-008` | Name input value updates to `بانک پاسارگاد` | `REC-014` (`EV-020`) | `VERIFIED_MATCH` |
| `INT-015` | `CLICK` | `ELM-012` | `STATE-007` | Categories list sub-panel opens displaying 34 category tiles | `REC-015` (`EV-017`) | `VERIFIED_MATCH` |

---

## 6. Deep Form & Backup Specification

- **Host Route:** `RTE-004`
- **Component File Specs:**
  - Detailed specification for Account creation in `web-re-output/forms/FRM-002-add-account.md`.
  - Detailed specification for Category creation in `web-re-output/forms/FRM-003-add-category.md`.
- **Backup & Restore Contract (`DEC-002`):**
  - **Unencrypted JSON Export:** Serializes all IndexedDB stores (`transactions`, `accounts`, `categories`, `meta`) into a single JSON file and triggers browser download.
  - **Encrypted Backup Export:** Prompts user for a backup passphrase, derives a key via PBKDF2 (100,000 iterations, SHA-256), and encrypts payload with AES-GCM (256-bit key, 12-byte IV). Saves `.rkz` binary file.
  - **Restore / Import:** Validates file schema version (`meta.v == 7`), confirms override with modal confirmation, and executes transactional write into IndexedDB.

---

## 7. Business Logic (`BR-XXX`), WASM & Hot-Path Baselines

- **Business Rule `DEC-002` (Local AES-GCM Backup Encryption):**
  - Web Crypto API `crypto.subtle.encrypt({ name: "AES-GCM", iv }, derivedKey, encodedData)`.
  - Zero plain passwords stored anywhere on device.
- **Business Rule `BR-001` (Zero-Loss Exact Arithmetic):**
  - Account initial balance (`ae-initial`) and calculated balance are stored strictly as integer Toman values.
- **Hot-Path Performance Baseline:**
  - Backup export serialization (< 10,000 records): `< 60 ms`.
  - AES-GCM encryption: `< 20 ms` in Web Worker or background task.

---

## 8. Network (`API-XXX`) & Client Storage Binding

- **Remote Network Calls:** `0` (Zero REST/GraphQL calls). 100% offline-first PWA operation.
- **Client Storage Binding:**
  - Engine: `IndexedDB` (`dbname: "rizkharj"`).
  - Stores Accessed:
    - `accounts`: Managed directly via `FRM-002`.
    - `categories`: Managed directly via `FRM-003`.
    - `meta`: Holds settings preferences (base currency, calendar type, dark/light theme).

---

## 9. Accessibility (`axe-core`) & Keyboard Navigation Spec

- **Accessibility Baseline Report:** Registered as `EV-021` (`web-re-output/evidence/a11y/RTE-004-reference-axe.json`).
- **Axe Violations:** `0 Critical`, `0 Serious` violations.
- **Keyboard Navigation Order:**
  - `Tab`: Navigates through list rows (`role="button"` or `<button>`) with clear focus rings (`ring-2 ring-sky-500`).
  - In Modal (`STATE-008`): Focus trapped inside dialog window; `Esc` dismisses modal without modifying state.
  - Directional Chevrons: Mirrored properly under `[dir="rtl"]` using logical CSS.

---

## 10. Route Acceptance Criteria (`AC-XXX`) & Unknowns (`UNK-XXX`)

- **`AC-011`:** Settings menu must display all primary sections with localized titles and current summary badges in `fa-IR` and `en-US`.
- **`AC-012`:** Submitting `FRM-002` with valid account title and initial balance must persist account in IndexedDB `accounts` store and update available account selectors across the app.
- **`AC-013`:** Exporting data must produce a valid JSON or encrypted `.rkz` file matching the schema version and containing all user transactions.
- **Unknowns (`UNK-XXX`):** `0` unresolved blockers for `RTE-004`.

