# START-HERE.md — Web RE & Reconstruction Autonomous Mission Control (v2.2.0 / Gov v3.1)

> 📌 **راهنمای سریع برای شما (فقط همین ۴ کار — نیازی به حفظ کردن هیچ دستوری نیست):**
> 1. فقط **یک بار** ۵ خطِ «بخش ۱» همین فایل (آدرس وب‌سایت، نوع محیط، مسیر پروژه مقصد، وضعیت احراز هویت و یادداشت اختیاری) را پر و ذخیره کنید.
> 2. در شروع کار (یا هر چت جدیدی که وسط پروژه باز کردید) فقط بنویسید: **`@START-HERE.md شروع کن`** *(یا `ادامه بده`)*.
> 3. در پایان هر مرحله، خودِ هوش مصنوعی دقیقاً به شما می‌گوید چه چیزی را چک کنید، وضعیت Validatorهای `v2.2.0` (`PASS` / `FAIL` / `BLOCKED`) چیست و چه جمله کوتاهی بنویسید (معمولاً **`تأیید، برو بعدی`** یا همراه با تأیید `AUTH-XXX` و تصمیمات `DECISIONS.md`).
> 4. هر وقت پیاده‌سازی یک فیچر/استوری وب تمام شد، خودِ هوش مصنوعی هشدار می‌دهد؛ آن‌وقت یک **چت جدید** باز کنید و فقط بنویسید: **`@START-HERE.md ممیزی مستقل را اجرا کن`**.

---

> **🤖 AI Agent Directive (Read First — Non-Negotiable):**
> This file is the **single, self-routing entry point** (`v2.2.0 / Gov v3.1`) for Web/SPA/SSR/WASM Reverse Engineering, Vertical-Slice BMAD Planning, Web Frontend Implementation routing, and Independent Parity Audit. It is a **Router ONLY**—never a competing orchestrator against universal `AGENTS.md` (`v3.1`).
> When the user attaches or references `@START-HERE.md` (even with a 2-word message like `"شروع کن"`, `"ادامه بده"`, `"تأیید، برو بعدی"`, or `"ممیزی مستقل"`):
> 1. Read **Section 1** inputs.
> 2. Execute **Section 2 (Preflight Check)** immediately (and confirm full reading of `SOUL.md` + `.agents/rules/web-general.md`).
> 3. Read `web-re-output/evidence/web-phase-state.json` (when present) and all existing **Cross-Session Continuity Artifacts** (`web-re-output/HANDOFF.md`, `web-re-output/MAP.md`, `web-re-output/DECISIONS.md`, `web-re-output/GLOSSARY.md`, and `_bmad-output/implementation-artifacts/{handoff,phase-status,implementation-plan,architecture-decisions}.md` when present). Never silently reopen `SETTLED` decisions.
> 4. If the user's message explicitly approves the preceding provisional phase/batch (e.g., `"تأیید، برو بعدی"`), FIRST promote `provisional_snapshot_path` to `approved_baseline_registry_path`, record its SHA-256 in `approved_baseline_registry_sha256`, and update `current_approved_phase` + `last_user_approval_at` in `web-re-output/evidence/web-phase-state.json` before starting the next phase.
> 5. Determine the exact single active stage using **Section 3 (State-Machine & Intent Router)**.
> 6. Read all governing protocol files for that stage **in full**.
> 7. Execute **ONLY that single active phase/batch/stage**, run all required automated diagnostics and the **Section 4 Unified Exit Gate** (`scripts/validate_web_re_artifacts.py` `v2.2.0` + `scripts/validate_web_golden_corpus.py` `v2.2.0`) autonomously, update continuity artifacts (`web-phase-state.json`, `MAP.md`, `HANDOFF.md`, `DECISIONS.md`, `GLOSSARY.md`), and **STOP** at the Hard Phase Boundary Stop.
> 8. End **every single response** with the mandatory Persian user guidance block defined in **Section 5**.

---

## 1. PROJECT INPUTS (ONLY SECTION THE USER EDITS ONCE)

Fill in these 5 lines before starting the project:

- **Target Website URL (Reference):** `https://rizkharj.com/app/?lang=fa`
- **Target Environment Class:** `PRODUCTION`
- **Target Project Root:** `/Users/iras/Projects/AiProjects/money`
- **Authentication / Dedicated Test Account Notes:** `None (Public Only) — Local-First Zero-Knowledge PWA (All state stored in client IndexedDB)`
- **Target Web Stack Preference & Out-of-Scope Notes (optional):** `React 19 / Next.js 15+ App Router + TypeScript + Tailwind CSS / Lucide Icons`

---

## 2. MANDATORY PREFLIGHT CHECK (AGENT RUNS AUTOMATICALLY)

Before starting work in any turn, inspect the filesystem and Git baseline (`git status --short`) without modifying user files. Confirm every required baseline governance, platform rule, schema (`v2.2.0`), validator (`v2.2.0`), and test file exists at its exact canonical path:

```text
<PROJECT_ROOT>/
├── START-HERE.md                                      # This file (Autonomous Web State-Machine Router, v2.2.0 / Gov v3.1)
├── SOUL.md                                            # Principal Engineering Charter & Truth States (Universal)
├── AGENTS.md                                          # Universal Core Engineering Orchestrator (v3.1)
├── WEB-REVERSE-ENGINEERING-PROTOCOL.md                # 5-Phase Web RE, REA 8-Pillar, Playwright/axe & 6-Dim Parity (v2.2.0 / Gov v3.1)
├── INDEPENDENT-ADVERSARIAL-AUDIT.md                   # Fresh-Session Read-Only Adversarial Audit & Code Review Protocol (Universal)
├── .agents/                                           # Standard Antigravity path (legacy .agent/ also accepted if present)
│   └── rules/
│       ├── web-general.md                             # Web Platform Profile (v3.1 / WRE v2.2.0 — Web RE Mode = ENABLED)
│       ├── web-bilingual-rtl-pixel.md                 # Bilingual (fa-IR/en-US), Logical-CSS RTL, Calendar & Pixel-Perfect Rules
│       └── senior-coding-patterns.md                  # Optional/Recommended coding patterns (+ stack rule e.g. nextjs/angular)
├── scripts/
│   ├── validate_web_re_artifacts.py                   # Cross-File Web Schema, Atomic AUTH & Phase-Gate Validator (v2.2.0)
│   ├── validate_web_golden_corpus.py                  # Standalone Web Golden Corpus, Wildcard, Tolerance & Error-Path Gate (v2.2.0)
│   ├── web_preflight_probe.py                         # Automated WRE-0 Host/Tool/Target Preflight Probe
│   ├── web_ui_explorer.mjs                            # Playwright+CDP+axe Exhaustive Explorer & 4-Stage Form Mapper
│   ├── web_visual_diff.mjs                            # Unmasked-Denominator Pixel Diff, Height Align & 50/50 Overlay Helper
│   ├── check_web_l10n_integrity.py                    # Bilingual JSON Parity, Logical-CSS RTL & Calendar Adapter Gate
│   └── tests/
│       └── test_web_validators.py                     # 29 Automated Positive & Negative Web Validator Self-Tests
└── web-re-output/
    └── evidence/
        ├── web-id-registry.schema.json                # Web Draft 2020-12 Schema (v2.2.0)
        ├── web-exploration-ledger.schema.json         # Web Draft 2020-12 Schema (v2.2.0)
        ├── web-traceability-matrix.schema.json        # Web Draft 2020-12 Schema (v2.2.0)
        └── web-phase-state.schema.json                # Web Draft 2020-12 Schema (v2.2.0)
```

*(Note: Runtime/output artifacts `web-re-output/evidence/web-phase-state.json`, `web-re-output/{HANDOFF,MAP,DECISIONS,GLOSSARY}.md`, `web-re-output/dependency-behaviors/`, `web-re-output/forms/`, `web-re-output/evidence/golden-cases.jsonl`, and `web-re-output/evidence/perf-baselines/` are initialized during Phases WRE-0/WRE-1—do NOT treat their absence before WRE-1 as a Preflight blocker.)*

**Preflight Guardrails:**
- If any required baseline file above (`START-HERE.md`, `SOUL.md`, `AGENTS.md`, `WEB-REVERSE-ENGINEERING-PROTOCOL.md`, `INDEPENDENT-ADVERSARIAL-AUDIT.md`, `.agents/rules/web-general.md`, kit `scripts/`, or `web-re-output/evidence/web-*.schema.json`) is missing or misplaced, **STOP immediately**, list the exact missing/misplaced paths, and ask the user to fix them before proceeding.
- If legacy conflicting web playbooks (e.g., `WEB_TO_NEXTJS_PLAYBOOK.md` or standalone 12-phase crawl prompts) still exist in the root, **ignore them completely** and remind the user to archive or remove them.
- If `<FULL_HTTPS_URL...>` or `<FULL_PATH_TO_PROJECT>` in Section 1 is still a placeholder, **STOP** and ask only for those missing values.
- **NO_SILENT_PASSIVE_FALLBACK (Hard Browser Lock):** Set `browser_required: true` and `static_proof_required: true` in `web-re-output/evidence/web-phase-state.json` (unless the user explicitly requests Static/Passive-Only Mode) and run `python3 scripts/web_preflight_probe.py --url "<TARGET_URL>" --require-browser --strict-governance` in WRE-0. If Playwright, Chromium, `@axe-core/playwright`, or `pixelmatch` is missing, **HARD STOP** and guide the user to run `npm install && npm run playwright:install`—NEVER silently downgrade to Passive-Only Mode without screenshots.
- In Phase WRE-0, verify Python `jsonschema` (`pip install jsonschema` — mandatory, zero fallback) and run `python3 scripts/tests/test_web_validators.py -v` (`Ran 29 tests ... OK`) to confirm the validator toolchain itself is healthy.

---

## 3. STATE-MACHINE & INTENT ROUTER (ZERO MANUAL TRIGGERS)

Determine the active stage from **`web-re-output/evidence/web-phase-state.json`** (primary authoritative state) verified against actual files on disk—**never rely on chat memory or mere file existence alone**:

### Step 3A — Check Explicit Audit Intent First
- If the user's message requests an **Independent Audit** (e.g., `"ممیزی مستقل"`, `"بازرسی مستقل"`, `"independent audit"`, `"WRE-4"`):
  - Route immediately to **Stage 6 (Phase WRE-4 — Fresh-Session Independent Adversarial Parity Audit)**.
  - Enforce **READ-ONLY mode** on target web source code.
  - Note: `AGENTS.md` Stage 7 (developer Code Review & adversarial self-review) is **NOT** a substitute for Fresh-Session Independent Audit. If the current chat wrote the web implementation, **REFUSE to self-audit** and output the **Section 5B New-Chat Audit Alert**.

### Step 3B — Otherwise, Route From `web-phase-state.json` + Disk Verification

| # | Authoritative State (`web-phase-state.json` & Disk) | Active Stage | Files Agent MUST Read in Full | Exact Scope of This Turn & Automated Exit Gates |
| :-: | :--- | :--- | :--- | :--- |
| **1** | `web-re-output/00-environment-report.md` does **NOT** exist OR `current_approved_phase == "NONE"` without an approved WRE-0 | **Phase WRE-0** (Environment, Validator Self-Test, REA Web MCP, Playwright/CDP & Auth Readiness) | `SOUL.md`, `AGENTS.md`, `.agents/rules/web-general.md`, `WEB-REVERSE-ENGINEERING-PROTOCOL.md` | Run Section 4.2 Diagnostic Suite (mandatory Python `jsonschema`, `python3 scripts/tests/test_web_validators.py -v`, `python3 scripts/web_preflight_probe.py --url "<TARGET_URL>"`, Node/npm, Playwright/Chromium, `axe-core`, Wakaru/WABT, Visual Diff libs, `rea doctor`, live MCP `tools/list` & `binary_session({})`), inspect initial URL headers/robots/auth passively, classify environment (`PRODUCTION`/`STAGING`/`LOCAL`), draft atomic Web `AUTH-XXX` `operations[]` entries (origin/method/RPM bounds), write `web-re-output/00-environment-report.md`, seed `web-re-output/HANDOFF.md` & `web-re-output/evidence/web-phase-state.json`, and **STOP**. |
| **2** | `current_approved_phase == "WRE-0"` (and `WRE-1` not yet approved) | **Phase WRE-1** (Passive Recon, Route/Bundle/WASM Discovery, Grilling Plan & `v2.2.0` Seeding) | `SOUL.md`, `AGENTS.md`, `.agents/rules/web-general.md`, `WEB-REVERSE-ENGINEERING-PROTOCOL.md`, `web-re-output/HANDOFF.md` | Run passive recon + sitemap/robots/DOM/JS-bundle/SourceMap/WASM discovery (REA Tier A/recovery), fingerprint web stack DNA, identify Vendor Pruning targets (GTM/GA4/Hotjar/etc.), author `01`–`06` & `99` (Coupled-Route Clusters, Wave Order, flagged compute/WASM/table hotspots), seed `GLOSSARY.md`, `DECISIONS.md` (numbered `DEC-XXX` Grilling decisions), `MAP.md`, `dependency-behaviors/*.md`, `web-*.json` files, and empty `golden-cases.jsonl`. Run `python3 scripts/validate_web_re_artifacts.py --evidence-dir web-re-output/evidence --phase WRE-1 --require-phase-state --require-static-proof` until `exit code 0 (PASS)`, save **provisional** snapshot (`web-id-registry-provisional.json`), update `web-phase-state.json` & `HANDOFF.md`, propose 1–2 routes, and **STOP**. |
| **3** | `current_approved_phase` is `"WRE-1"` or `"WRE-2"`, and un-dossiered / un-verified in-scope `RTE-XXX` routes remain (or `visual_thresholds.status != "APPROVED"`, or pending `verification_policy` approvals) | **Phase WRE-2** (Controlled Exploration, Deep Forms, Responsive/A11y, Golden Recording & 1–2 Route Dossiers/Turn) | `SOUL.md`, `AGENTS.md`, `.agents/rules/web-general.md`, `WEB-REVERSE-ENGINEERING-PROTOCOL.md`, `web-re-output/{HANDOFF,MAP,DECISIONS,GLOSSARY}.md` | Process **at most 1–2 routes** (use 1 route for form-heavy/dashboard pages), write 10-section Route Dossiers (`web-re-output/routes/`), map Form Conditional Dependency Trees (`FRM-XXX` in `web-re-output/forms/`), capture sanitized HAR/API/WS (`API-XXX`), multi-viewport screenshots (`Desktop`/`Tablet`/`Mobile`), `axe-core` Accessibility audit, and Section 6.4 Semantic-Trap + BR-level Error-Path Reference cases into `web-re-output/evidence/golden-cases.jsonl` (plus optional `perf-baselines/` for flagged hot paths). Update `02`–`09`, `dependency-behaviors/*.md` & `web-*.json` files (respecting atomic `AUTH-XXX`). Run unified `python3 scripts/validate_web_re_artifacts.py --evidence-dir web-re-output/evidence --phase WRE-2 --baseline-registry <approved_baseline> --check-files --require-phase-state --require-static-proof --require-browser --with-golden-gate` (capture via `node scripts/web_ui_explorer.mjs --probe-icons --fill-forms`) until `combined_exit_code == 0 (PASS)`, save **provisional** snapshot, update continuity files, verify Gates 1–15, and **STOP**. |
| **4** | All in-scope `RTE-XXX` dossiers, `visual_thresholds`, and `verification_policy` entries are approved (`current_approved_phase == "WRE-2"` and all scope routes done), and `WRE-3` is not yet approved | **Phase WRE-3** (REA Bundle Export, Figma/Reconstruction Specs & Vertical-Slice BMAD Handoff) | `SOUL.md`, `AGENTS.md`, `.agents/rules/web-general.md`, `WEB-REVERSE-ENGINEERING-PROTOCOL.md`, `web-re-output/{HANDOFF,MAP,DECISIONS,GLOSSARY}.md` | Export `rea-obligation-ledger.json` & `rea-evidence-bundle.json`, finalize evidence-backed `openapi.yaml` (zero invented fields), Figma-ready specs (`design-tokens.json` + component/page specs), framework-independent `web-re-output/10-figma-and-reconstruction-spec.md`, complete `web-traceability-matrix.json` (including `GC-XXXX` links; zero `PENDING` reference records), and generate dependency-ordered Vertical-Slice BMAD Stories (`STORY-XXX` + `external_story_key`). Run unified `python3 scripts/validate_web_re_artifacts.py --evidence-dir web-re-output/evidence --phase WRE-3 --baseline-registry <approved_baseline> --check-files --require-phase-state --with-golden-gate` until `combined_exit_code == 0 (PASS)`, save **provisional** snapshot, update `web-phase-state.json`/`MAP.md`/`HANDOFF.md`, and **STOP** (do NOT write application code). |
| **5** | `current_approved_phase == "WRE-3"` (approved BMAD Stories exist, uncompleted Stories remain, and user did NOT request Independent Audit) | **Web Implementation** (Routed to Universal `AGENTS.md` v3.1 Stages 1–7 + `web-general.md`) | `SOUL.md`, `AGENTS.md`, `.agents/rules/web-general.md`, applicable stack rules, active `_bmad-output/implementation-artifacts/{handoff,phase-status,implementation-plan,architecture-decisions}.md` & `web-re-output/{DECISIONS,GLOSSARY}.md` | **Do NOT bypass `AGENTS.md` (`v3.1`):** Detect the single active approved BMAD Story and execute **ONLY its next authorized `AGENTS.md` lifecycle stage** (Stages 1–7, including Stage 2 Architectural Stress-Test + Risk-Adaptive Frozen `SCN-XX`). For Tier 2–4, execute **one implementation phase per turn**, record decoupled `Truth State` + `Phase Approval: PENDING`, and obey the Stage 5 Hard Stop (do NOT blindly run the `WRE-4` validator inside Stage 5). Enter Stage 6 only after all phases are `Verified` + `Phase Approval: APPROVED` (`0` blockers), running isolated regression + mapped `golden-cases.jsonl` replay (`0` mismatches before any hot-path benchmark), then execute mandatory **Stage 7 Post-Task Code Review & Adversarial Self-Review** (`Final Approval: PENDING`). Update `_bmad-output/implementation-artifacts/` & `web-re-output/evidence/web-traceability-matrix.json`, **STOP**, and when Story delivery completes, output the **Section 5B New-Chat Audit Alert**. |
| **5B** | `current_in_progress_phase == "AWAITING_WRE4_AUDIT"` (Story Stage 7 finished, Fresh-Session `WRE-4` NOT yet completed, and user did NOT open a fresh audit session) | **HARD LOCK — Awaiting Fresh-Session WRE-4 Audit** | `START-HERE.md`, `web-re-output/evidence/web-phase-state.json` | **REFUSE to start the next Story** even if the user types `ادامه بده` or `تأیید، برو بعدی`. Print the exact **Section 5B New-Chat Audit Alert** (`🚨 هشدار مهم — زمان ممیزی مستقل در چت جدید`) naming `active_story_id`, and **STOP**. |
| **6** | Explicit user request for Independent Audit (`Step 3A`) | **Phase WRE-4** (Fresh-Session Independent Adversarial Parity Audit & Line-by-Line Code Review) | `SOUL.md`, `INDEPENDENT-ADVERSARIAL-AUDIT.md`, `WEB-REVERSE-ENGINEERING-PROTOCOL.md` (Phase WRE-4), `web-re-output/{HANDOFF,MAP,DECISIONS,GLOSSARY}.md` | **READ-ONLY on Target Web code.** Import `rea-evidence-bundle.json`, register target deployment (`SITE-XXX`, `target_side: "target"`), replay all active `INT-XXX` (`target_side: "target"`), `FRM-XXX`, `JRN-XXX`, `AC-XXX`, Frozen `SCN-XX`, and `golden-cases.jsonl` (happy + error paths; Reference Oracle kept strictly separate from `HUMAN_CURATED_REGRESSION`; Correctness-Before-Benchmark on flagged hot paths), execute 3-layer multi-viewport visual comparisons (`node scripts/web_visual_diff.mjs` -> `VCMP-XXX`) + `axe-core` Accessibility parity (`A11Y-XXX`) + `INDEPENDENT-ADVERSARIAL-AUDIT.md` Section 2E line-by-line Code Review, run unified `python3 scripts/validate_web_re_artifacts.py --evidence-dir web-re-output/evidence --phase WRE-4 --baseline-registry <approved_baseline> --check-files --require-phase-state --with-golden-gate` (`0/1/2`), deliver `web-re-output/98-parity-gap-report.md` with 4-Axis / 6-Dimension metrics + **Recorded Coverage Horizon**, update `web-phase-state.json`/`MAP.md`/`HANDOFF.md`, and **STOP**. |

---

## 4. UNIFIED VALIDATION CONTRACT, SNAPSHOT PROMOTION & VERDICT PRECEDENCE (`v2.2.0`)

Every WRE-2, WRE-3, and WRE-4 exit gate runs the **single unified command** (`python3 scripts/validate_web_re_artifacts.py --evidence-dir web-re-output/evidence ... --with-golden-gate --require-phase-state`), which executes both `validate_web_re_artifacts.py` (`v2.2.0`) and `validate_web_golden_corpus.py` (`v2.2.0`) and computes a deterministic combined verdict:

> **Strict Verdict Aggregation Precedence:**
> `Any FAIL (exit 1) -> FAIL (exit 1)` | `Else any BLOCKED (exit 2) -> BLOCKED (exit 2)` | `Else -> PASS (exit 0)`
> A `PASS` from one validator NEVER overrides a `FAIL` or `BLOCKED` from the other.

| Combined Exit Code | Combined Verdict | Meaning | Required Agent Behavior |
| :-: | :---: | :--- | :--- |
| **`0`** | **`PASS`** | Zero `blockers[]` and zero `blocked_gates[]` across both validators (full Draft 2020-12 schema, strict ISO-8601, atomic Web `AUTH-XXX`, append-only baseline, honest Registry denominators, BR-level Golden Reference + Error-Path coverage, approved Wildcards/Tolerances, multi-viewport visual & A11y checks). | Save **provisional** snapshot (`web-re-output/evidence/.snapshots/web-id-registry-provisional.json`), record validation result in `web-phase-state.json`, and request user approval (`Approval: PENDING`). Promote to `approved_baseline_registry_path` **only after** explicit user approval. |
| **`1`** | **`FAIL`** | One or more `blockers[]` in either validator. | **Hard Stop.** In Phases WRE-1/WRE-2/WRE-3, fix every blocker and re-run until `exit code 0`. In Phase WRE-4, report honestly as `FAIL` and recommend revoking any prior `Verified` claim. |
| **`2`** | **`BLOCKED`** | Zero `blockers[]`, but one or more `blocked_gates[]` (e.g., Auth/CAPTCHA-blocked routes, Static/Passive-Only Mode blocking visual/runtime checks, or opaque Canvas/WebGL surface). | **Never claim `PASS` or `Verified`.** Report honestly as `BLOCKED`, list every blocked gate, and ask the user whether to resolve the blocker (e.g., provide test credentials / grant `AUTH-XXX`) or accept the documented limitation. |

---

## 5. MANDATORY PERSIAN USER GUIDANCE BLOCK (END OF EVERY TURN)

At the very end of **every** response (after stopping at the phase/batch/stage boundary), the agent MUST print one of the two Persian guidance boxes below so the user always knows exactly what to inspect and what short sentence to type next.

### 5A — Standard Phase / Batch / Stage Stop Guidance
```markdown
---
### 🧭 راهنمای قدم بعدی برای شما
- **مرحله فعلی که تمام شد:** `<نام فاز WRE-X یا شناسه مسیرهای RTE-XXX یا استیج AGENTS.md>`
- **وضعیت فنی و تأیید:** `Truth: <Verified/Partial/Failed/Blocked> | Approval: PENDING`
- **وضعیت Validator تجمیعی وب (`v2.2.0`):** `<PASS (کد ۰) یا FAIL (کد ۱) یا BLOCKED (کد ۲) یا اجرا نشد (فاز WRE-0 / استیج پیاده‌سازی)>`
- **جزئیات دو گیت:** `web_re_artifacts: <وضعیت>` | `web_golden_corpus: <وضعیت یا NOT_RUN>`
- **چه فایل‌هایی را الان نگاه کنید:** `<فهرست ۱ تا ۳ فایل کلیدی + web-re-output/HANDOFF.md یا DECISIONS.md در صورت داشتن تصمیم باز>`
- **قدم بعدی دقیقاً چه کار می‌کند؟ (پیش‌نمایش شفاف قبل از اجرا):** `<مثلاً: در فاز WRE-2 با Playwright (web_ui_explorer.mjs) مسیرهای RTE-001..002 را در ۳ سایز Desktop/Tablet/Mobile و دو زبان بررسی می‌کنم، همه منوها/آیکون‌ها/دکمه‌ها را کلیک و فرم‌ها را ۴ مرحله‌ای تست می‌کنم، اسکرین‌شات و axe-core می‌گیرم — یا در Stage 5 حلقه اصلاح پیکسل‌پرفکت و چک دوزبانه را اجرا می‌کنم>`
- **پیش‌نیازها و کارهایی که قبل از تأیید باید آماده کنید (اکانت تست / مجوز / تصمیم):** `<مثلاً: ۱) اجرای npm install && npm run playwright:install در صورت نصب نبودن؛ ۲) تأیید مجوز AUTH-XXX برای لاگین/فرم روی Staging؛ ۳) تأیید تصمیمات DECISIONS.md — یا «هیچ پیش‌نیاز اضافه‌ای ندارد»>`
- **برای رفتن به مرحله بعدی، دقیقاً همین جمله را بفرستید:**
> `<جمله آماده کوتاه، مثلاً: «تأیید، برو بعدی» یا «تأیید، AUTH-001 مجاز و تصمیمات DECISIONS.md تأیید است، برو بعدی»>`
```

### 5B — Mandatory New-Chat Alert (After Completing a Web Vertical-Slice Story OR If Asked to Self-Audit)
```markdown
---
### 🚨 هشدار مهم — زمان ممیزی مستقل در چت جدید
پیاده‌سازی این بخش/استوری تمام شد (یا درخواست ممیزی در همین چت ثبت شد). طبق قانون عدم خود-ممیزی (`INDEPENDENT-ADVERSARIAL-AUDIT.md`)، همین چت **نباید** کد خودش را تأیید کند (Stage 7 خود-بازبینی است و جایگزین ممیزی مستقل نیست).

**کار بعدی شما (فقط ۲ قدم):**
1. این چت را ببندید و یک **چت جدید** (ترجیحاً با مدل یا ارائه‌دهنده متفاوت) باز کنید.
2. در چت جدید فقط این جمله را بفرستید:
> `@START-HERE.md ممیزی مستقل را اجرا کن`
```