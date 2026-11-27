---
trigger: always_on
description: Platform-general architecture, verification, code-review, origin-protection, and optional Web Reverse Engineering rules for web/frontend repositories. Complements root web-general.md without duplicating core governance.
---

# Web / Frontend Platform Profile (`web-general.md`, v3.1 / WRE v2.2.0)

This rule supplies web-specific boundaries, security/origin safeguards, verification checks, commands, and optional Web Reverse Engineering hooks to the universal `AGENTS.md` orchestrator.

---

## 1. PROJECT CONFIGURATION *(Customize 1x Per Web Project)*

| Setting | Value *(Replace Defaults With Project Reality — Verify Against `package.json`/Lockfile)* |
| :--- | :--- |
| **Project & Stack** | `TypeScript / React 19 + Vite / Next.js 15+ App Router / Tailwind CSS` |
| **Stack Rule & Skills** | `.agents/rules/web-bilingual-rtl-pixel.md` + `.agents/rules/react-expert.md` + `.agents/rules/senior-coding-patterns.md` |
| **Work-Item Tracker** | `_bmad-output/implementation-artifacts/sprint-status.yaml` |
| **Format Command** | `npx prettier --check <affected paths>` |
| **Typecheck & Lint** | `npm run lint` and `npm run typecheck` |
| **Unit / Component Tests (Stage 5)** | `npm test -- <relevant paths>` |
| **Build Check** | `npm run build` |
| **Isolated E2E, Responsive & A11y (Stage 5/6)** | `npx playwright test <relevant specs>` *(with `@axe-core/playwright`)* |
| **Web Reverse Engineering Mode** | `ENABLED (WEB-REVERSE-ENGINEERING-PROTOCOL.md v2.2.0)` |

---

## 2. WEB LAYER BOUNDARIES, CONTRACTS & ORIGIN PROTECTION

- **Strict Layer Flow:** Enforce `Route/Page -> State/Hooks/Store -> Domain/Validation -> API/Storage Adapter`. Keep shared libraries decoupled from host-app routing/state via clean DI/contracts.
- **Live Contracts Over Mocks:** Validate payloads strictly against real backend/OpenAPI schemas. Offline mock/fixture modes are allowed ONLY when explicitly approved in `architecture-decisions.md` / `DECISIONS.md`—never silently replace live service calls with placeholders.
- **Lockfile & YAGNI:** Verify actual framework/packages from `package.json` and lockfile before coding; do not introduce unneeded SSR, theme wrappers, middleware, or i18n layers without verified requirements.
- **Production & Origin Pinning:** Mutating HTTP requests (`POST`/`PUT`/`PATCH`/`DELETE`) against `PRODUCTION` or `UNKNOWN_TREAT_AS_PRODUCTION` targets are strictly forbidden. Automated browser/API tests must run strictly against isolated local/staging origins with synthetic data.

---

## 3. WEB-SPECIFIC VERIFICATION & STAGE 7 CODE REVIEW CHECKS

Apply these platform checks inside `AGENTS.md` Stages 2, 5, 6, and 7:
- **Forms, States & Reload Durability:** Test conditional form branches, exact validation messages/ARIA alerts, HTTP error recovery (`400/401/403/404/422/429/500` + offline via Fault Injection), and full `page.reload()` persistence durability.
- **Bilingual Regional Contract & Logical-CSS RTL (`web-bilingual-rtl-pixel.md`):** Run `python3 scripts/check_web_l10n_integrity.py --project-root . --require-bilingual` (`exit code 0`) in Stages 5 & 7. Enforce `AppCalendarAdapter` (Jalali in `fa-IR`, Gregorian in `en-US`), zero hardcoded UI strings, logical CSS/Tailwind (`ms-/me-/ps-/pe-`), `letter-spacing: 0` on Persian, live `<html lang/dir>` switch without state loss, and mandatory frozen scenarios `SCN-L10N-FA`, `SCN-L10N-EN`, `SCN-L10N-SWITCH`.
- **Stage 5 Multi-Viewport Pixel-Perfect Convergence Loop & A11y:** Verify Desktop/Tablet/Mobile breakpoints (`1440`/`768`/`390`) across BOTH locales for zero horizontal overflow, run `@axe-core/playwright` (`0` new Critical/Serious violations), assert keyboard navigation (`Tab`/`Enter`/`Esc`/focus traps), and run `node scripts/web_visual_diff.mjs --overlay-out ... --align-height crop-min --max-diff-pct 1.5` against Reference captures (iterating up to 5 times until `PASS`, or stopping honestly as `Partial`/`Failed`).
- **High-Risk Multi-Factor Logic (`SCN-XX`):** Use `3-way` / `t-way` or Exhaustive coverage when combining Auth/RBAC roles, conditional form trees, pricing/currency precision, and RTL/i18n/Jalali calendar rules.
- **Web Code Review (Stage 7):** Flag unjustified `any` or unchecked `!`, Server/Client boundary leaks, XSS/innerHTML/CSRF/CSP flaws, secrets/tokens exposed in client bundles or logs, undisposed event listeners/RxJS subscriptions/`AbortController`/timers/WebSockets, and unapproved third-party trackers.

---

## 4. OPTIONAL WEB REVERSE ENGINEERING HOOK *(Active Only When Mode = ENABLED)*

- **Authoritative Protocol:** Read `WEB-REVERSE-ENGINEERING-PROTOCOL.md` (`v2.2.0`) in full before any Web RE task. It exclusively owns Phases `WRE-0..WRE-4`, Playwright/CDP exploration (`scripts/web_ui_explorer.mjs`), `web-re-output/evidence/web-phase-state.json`, atomic Web `AUTH-XXX` origin/method bounds, the Phase `WRE-1` **Vendor Pruning List**, `golden-cases.jsonl`, and tolerance/wildcard rules.
- **Strict Lifecycle Boundary:**
    - `WRE-0..WRE-3` crawl and specify the reference site only—zero target app implementation.
    - Engineering Stages 1–7 implement approved vertical-slice Stories (`START-HERE.md` routes to `AGENTS.md` and never overrides Phase Stops). Use extracted `design-tokens.json` and real assets (`public/`), exclude all Vendor Pruning trackers unless explicitly authorized, run mapped `golden-cases.jsonl` replay and `node scripts/web_visual_diff.mjs` during Stages 5–6, and treat `web-re-output/evidence/web-traceability-matrix.json` as Single Source of Truth.
    - **Scope-Locked Validator:** Run `scripts/validate_web_re_artifacts.py` (`0=PASS`, `1=FAIL`, `2=BLOCKED`) ONLY at `WRE-0..WRE-3` phase exits (`--phase <active-WRE-phase>`) and during Fresh-Session `WRE-4` Independent Audit (`--evidence-dir web-re-output/evidence --phase WRE-4 --baseline-registry web-re-output/evidence/.snapshots/web-id-registry-WRE-3.json --check-files --require-phase-state --with-golden-gate`). Never blindly execute the `WRE-4` validator inside routine Stage 5 turns.
- **Mandatory Stage 7 -> Fresh-Session WRE-4 Audit Lock (Always-On):** When `Web Reverse Engineering Mode = ENABLED`, every vertical-slice Story is treated as a mandatory **Tier 4 Independent Audit Gate**. Upon completing `AGENTS.md` Stage 7 for any Story, you MUST:
  1. Set `web-re-output/evidence/web-phase-state.json -> current_in_progress_phase = "AWAITING_WRE4_AUDIT"` and `active_story_id = "<STORY-XXX>"`.
  2. Print the exact Persian **Section 5B New-Chat Independent Audit Alert** from `START-HERE.md` (`🚨 هشدار مهم — زمان ممیزی مستقل در چت جدید`).
  3. Refuse to start the next Story until Fresh-Session `WRE-4` (`INDEPENDENT-ADVERSARIAL-AUDIT.md`) completes and updates `independent_audit_status`.