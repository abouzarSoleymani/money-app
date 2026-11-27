# Implementation Plan — STORY-010 (`BMAD-STORY-010`: Smart Debt Payoff Planner & People Debts Engine)

> **Work Item:** `STORY-010` (`BMAD-STORY-010` — Smart Debt Payoff Planner, Snowball/Avalanche Simulator & Personal Debts/Credits Engine)  
> **Tier:** Tier 2 (Multi-layer feature: Modal UI + HomeView Section 7 Integration + Financial Simulation + People Management + Bilingual i18n + Playwright E2E Suite)  
> **Git Baseline:** Branch `main` @ `HEAD 50e2d89`  
> **Governing Contracts:** `BR-001`, `web-bilingual-rtl-pixel.md`, `senior-coding-patterns.md`, `types/index.ts` (`PersonItem`, `LoanItem`, `DebtItemInput`)  

---

## 1. Stage 2 Architectural Stress-Test (Verdict: `CLEAN`)

1. **Boundaries & ADRs:**
   - Pure financial calculation via `simulateDebtPayoff(debts, extraMonthly, strategy)` in `src/utils/financial.ts`.
   - Aggregates bank loans from `state.meta.loans` (remaining principal and implied APR) and personal debts from `state.meta.people`.
   - Zero hardcoded Persian UI strings: 100% i18n key parity across `fa.json` and `en.json` (add complete `debtPlanner` block).
   - Accessible error handling: inline `role="alert"` error feedback replacing legacy `alert()`.
   - Dialog dismissal: register `Escape` key listener (`window.addEventListener('keydown')`) for accessibility parity.
2. **Failure Modes:**
   - Empty person name: inline `role="alert"` validation error (`error_path_applicability: REQUIRED`).
   - Zero or non-numeric extra monthly payment clamped to 0.
   - Deletion of contact: confirmation prompt before removal.
   - Live locale switch (`fa` <-> `en`): immediate re-render of layout direction, labels, strategy cards, numbers, and formatted currencies without state loss.
3. **Root Cause vs. Symptom:**
   - Connect Debt Planner entry point cleanly in `HomeView.tsx` Section 7 with `#btn-open-debt-planner` and `#debt-card`.
   - Display net debt/credit balance on `HomeView.tsx`.
4. **Simplicity:**
   - Reuses existing `simulateDebtPayoff` without new external dependencies.

---

## 2. Frozen Scenario Matrix (`SCN-01`..`SCN-08`)

| `SCN-XX` | Criterion / Rule | Scenario Description | Target Layer | Error Path | Owning Phase |
| :--- | :--- | :--- | :--- | :---: | :---: |
| `SCN-01` | `AC-026` | Debt planner modal renders strategy selector (Snowball & Avalanche) and extra monthly slider with 0 horizontal overflow in `fa-IR` and `en-US` | UI + E2E | No | Phase 1 |
| `SCN-02` | `AC-027` | Switching strategy between Snowball and Avalanche dynamically updates debt payoff schedule and total interest | Domain + UI | No | Phase 1 |
| `SCN-03` | `AC-027` | Adjusting extra monthly payment slider dynamically updates debt-free timeline (`totalMonths`) and total interest paid | Domain + UI | No | Phase 1 |
| `SCN-04` | `AC-028` | Debts breakdown correctly aggregates active bank loans and personal debts from `state.meta.loans` and `state.meta.people` | State + Domain | No | Phase 1 |
| `SCN-05` | `AC-029` | Add Person form validates empty name and displays accessible inline `role="alert"` (`error_path_applicability: REQUIRED`) | UI + E2E | **REQUIRED** | Phase 1 |
| `SCN-06` | `AC-029` | Add Person form validates and persists new debt contact into `meta.people` with positive (credit) or negative (debt) initial balance | State + E2E | No | Phase 1 |
| `SCN-07` | `AC-030` | Delete person removes contact from `meta.people` and updates active debt planner schedule | State + E2E | No | Phase 1 |
| `SCN-08` | `A11Y` | Accessibility audit with axe-core yields 0 Critical/Serious violations; `Escape` key dismisses modal | E2E + A11y | No | Phase 1 |

---

## 3. Phase 1: `STORY-010` Implementation Manifest

- **Goal:** Transform `DebtPlannerModal.tsx` into a production-grade, 100% localized, accessible debt and personal credit management module with Snowball/Avalanche debt payoff simulator, people contacts CRUD, HomeView integration, and automated Playwright E2E coverage.
- **Phase File Manifest:**
  - **Create:**
    - `e2e/story-010-debt-planner.spec.ts`
  - **Modify:**
    - `src/i18n/fa.json` & `src/i18n/en.json` (add complete `debtPlanner` block)
    - `src/components/modals/DebtPlannerModal.tsx` (fully localized, accessible inline `role="alert"`, keyboard `Escape` listener, strategy selector, slider, people CRUD)
    - `src/components/views/HomeView.tsx` (connect `#btn-open-debt-planner` and `#debt-card` in Section 7)
    - `_bmad-output/implementation-artifacts/phase-status.md`
    - `_bmad-output/implementation-artifacts/web-sprint-status.yaml`
    - `web-re-output/HANDOFF.md`
    - `_bmad-output/implementation-artifacts/handoff.md`
    - `web-re-output/evidence/web-phase-state.json`
- **Verification Commands:**
  - `npm run typecheck && npm run lint && npm run build`
  - `npx playwright test e2e/story-010-debt-planner.spec.ts`
  - `npx playwright test --project=chromium-desktop-1440-fa`
