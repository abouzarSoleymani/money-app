# Route Dossier: RTE-006 — Biometric & PIN Security Lock Screen

> **Route ID:** `RTE-006`  
> **Route Slug:** `lock`  
> **Canonical Target URL:** `https://rizkharj.com/app/#/lock?lang=fa`  
> **Status:** `ACTIVE` (Verified in Phase `WRE-2`)  
> **Linked Host Forms:** N/A (PIN Numeric Keypad Screen)  
> **Linked Business Rules:** `BR-005` (PIN Security Verification, Hash Comparison and Anti-Brute-Force Rate Limiting)  
> **Primary Ground Truth Evidence:** `EV-001` (HTML Shell), `EV-026` (Desktop 1440x900 PNG), `EV-027` (Tablet 768x1024 PNG), `EV-028` (Mobile 390x844 PNG), `EV-029` (axe-core report)

---

## 1. Identity, URL Pattern, Auth & Preconditions

- **Canonical URL Pattern:** `/app/#/lock?lang=fa` (or root shell guard `#lock` displayed upon app start / resume when PIN security is enabled)
- **Query Parameter & Sub-Route Semantics:**
  - `lang`: Active locale code (`fa` for Persian RTL, `en` for English LTR).
  - Sub-views managed via client overlay:
    - `STATE-011`: Fullscreen lock overlay with 4-dot PIN entry display, numeric virtual keypad (0-9, backspace, clear), and biometric unlock button (Fingerprint / FaceID via WebAuthn API).
- **SSR vs. CSR Execution Mode:** 100% Client-Side Rendered (CSR). All PIN verification and cryptographic hashing occur strictly on-device in Web Crypto API.
- **SEO & Head Metadata:**
  - `<title>`: `قفل امنیتی | ریزخرج`
  - Direction: `<html lang="fa" dir="rtl">` (in Persian) / `<html lang="en" dir="ltr">` (in English).
- **Authentication & Authorization Preconditions:**
  - Requires `localStorage.getItem("rk_pin_enabled") === "1"`. When active, all user financial views are blocked until PIN or biometric authentication succeeds.

---

## 2. Visual, Computed CSS, Shared Components & Figma Layout Spec

### 2.1 Multi-Viewport Visual Evidence
- **Desktop (1440x900):** Registered as `EV-026` (`web-re-output/evidence/screenshots/reference/RTE-006/desktop-1440.png`).
- **Tablet (768x1024):** Registered as `EV-027` (`web-re-output/evidence/screenshots/reference/RTE-006/tablet-768.png`).
- **Mobile (390x844):** Registered as `EV-028` (`web-re-output/evidence/screenshots/reference/RTE-006/mobile-390.png`).
- **Accessibility Report:** Registered as `EV-029` (`web-re-output/evidence/a11y/RTE-006-reference-axe.json`).

### 2.2 Computed CSS Tokens & Design Palette
- **Lock Background:** `fixed inset-0 bg-slate-900 text-white z-50 flex flex-col items-center justify-center p-6 select-none`
- **PIN Dot Indicators:**
  - Container: `flex items-center gap-4 my-8`
  - Empty Dot: `w-4 h-4 rounded-full border-2 border-slate-600 bg-transparent transition-all duration-200`
  - Filled Dot: `w-4 h-4 rounded-full border-2 border-sky-500 bg-sky-500 scale-110 shadow-lg shadow-sky-500/50 transition-all duration-200`
  - Error Shake Animation: `@keyframes shake { 0%, 100% { transform: translateX(0); } 20%, 60% { transform: translateX(-8px); } 40%, 80% { transform: translateX(8px); } }`
- **Keypad Buttons (`[data-pin]`):**
  - Grid: `grid grid-cols-3 gap-4 max-w-xs w-full`
  - Key Button: `w-20 h-20 rounded-full bg-slate-800/80 hover:bg-slate-700/80 active:bg-sky-600 text-2xl font-bold flex items-center justify-center border border-slate-700 transition-colors cursor-pointer`
  - Action Keys (Backspace / Clear): `text-sm font-medium text-slate-400 hover:text-white`
- **Typography:**
  - Digits: Localized Persian digits (`۰-۹`) under `fa` locale; Latin (`0-9`) under `en` locale.

---

## 3. Responsive Behavior Matrix (Desktop / Tablet / Mobile)

| Viewport Class | Resolution | Layout Structure | Keypad Placement | Horizontal Overflow |
| :--- | :--- | :--- | :--- | :--- |
| **Desktop** | `1440x900` (`ENV-001`) | Centered lock container with generous spacing; supports physical keyboard number pad input. | Centered in viewport (`max-w-xs`). | `0 px` (asserted) |
| **Tablet** | `768x1024` (`ENV-002`) | Centered modal keypad with enlarged touch targets (`w-20 h-20`). | Centered in viewport. | `0 px` (asserted) |
| **Mobile** | `390x844` (`ENV-003`) | Fullscreen touch interface optimized for one-handed thumb interaction. | Lower half of mobile screen for ergonomic access. | `0 px` (asserted) |

---

## 4. Element Inventory (`ELM-XXX`)

| Element ID | Entity Kind | Selector / ARIA Role | Accessible Name (fa-IR) | Description |
| :--- | :--- | :--- | :--- | :--- |
| `ELM-018` | `INTERACTIVE` | `button[data-pin]` | `کلیدهای عددی صفحه کلید (۰-۹)` | Numeric keypad buttons for entering 4-digit PIN. |
| `ELM-019` | `INTERACTIVE` | `button[data-action="pin-clear"]` | `پاک کردن رمز ورود` | Keypad action button clearing entered PIN digits or backspacing. |

---

## 5. Exhaustive Interaction & State-Transition Table (`INT-XXX`)

| Interaction ID | Trigger | Element ID | Pre-State | Post-State / Transitions | Verified In | Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `INT-018` | `CLICK` | `ELM-018` | `STATE-011` | Fills next PIN dot indicator. Upon 4th digit, triggers hash comparison in `BR-005`. | `REC-018` (`EV-026`) | `VERIFIED_MATCH` |
| `INT-019` | `CLICK` | `ELM-019` | `STATE-011` | Clears all entered PIN dots and resets entry buffer. | `REC-019` (`EV-026`) | `VERIFIED_MATCH` |

---

## 6. Deep Form & Keypad Specification

- **Host Route:** `RTE-006`
- **PIN Architecture:**
  - Length: Exact 4-digit numeric code.
  - Storage: SHA-256 salted hash in `localStorage.getItem("rk_pin_hash")`.
  - Salt: Stored in `localStorage.getItem("rk_pin_salt")`.
  - Rate Limiting: 5 consecutive failed attempts lock the keypad for 30 seconds with a countdown timer.

---

## 7. Business Logic (`BR-XXX`), WASM & Hot-Path Baselines

- **Business Rule `BR-005` (PIN Security Verification & Anti-Brute-Force Rate Limiting):**
  - Verification logic:
    ```javascript
    const hash = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(salt + pin));
    const hex = Array.from(new Uint8Array(hash)).map(b => b.toString(16).padStart(2, "0")).join("");
    if (hex === storedHash) {
      unlockApp();
    } else {
      triggerShakeAnimation();
      incrementFailedAttempts();
    }
    ```
- **Hot-Path Performance Baseline:**
  - SHA-256 hash evaluation: `< 2 ms`.

---

## 8. Network (`API-XXX`) & Client Storage Binding

- **Remote Network Calls:** `0` (Zero network calls).
- **Client Storage Binding:**
  - `localStorage`: `rk_pin_enabled`, `rk_pin_hash`, `rk_pin_salt`, `rk_pin_failed_attempts`.

---

## 9. Accessibility (`axe-core`) & Keyboard Navigation Spec

- **Accessibility Baseline Report:** Registered as `EV-029` (`web-re-output/evidence/a11y/RTE-006-reference-axe.json`).
- **Axe Violations:** `0 Critical`, `0 Serious` violations.
- **Keyboard Navigation Order:**
  - Numeric Keypad: Listeners attached to physical keyboard numbers (`0-9`), `Backspace`, and `Escape`.
  - ARIA Live Region announces remaining attempts and errors (`aria-live="assertive"`).

---

## 10. Route Acceptance Criteria (`AC-XXX`) & Unknowns (`UNK-XXX`)

- **`AC-016`:** Entering the correct 4-digit PIN must immediately dismiss the lock screen and reveal user financial data.
- **`AC-017`:** Entering an incorrect PIN must trigger visual error feedback, clear digits, and decrement remaining attempt counter.
- **Unknowns (`UNK-XXX`):** `0` unresolved blockers for `RTE-006`.

