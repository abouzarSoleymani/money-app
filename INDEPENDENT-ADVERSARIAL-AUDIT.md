# Independent Adversarial Audit Protocol (Stack-Agnostic, v2.1.0)

> 📌 **راهنمای سریع استفاده در هر پروژه (بدون نیاز به پرامپت طولانی):**
> 1. پس از پایان پیاده‌سازی هر تسک، چت توسعه‌دهنده را ببندید و یک **چت جدید** (ترجیحاً با مدل متفاوت برای تغییرات حساس) باز کنید.
> 2. فقط همین دستور کوتاه را بفرستید:
     >    - اگر فایل تیکت/PRD/AC دارید: **`@INDEPENDENT-ADVERSARIAL-AUDIT.md ممیزی کن — AC: <مسیر فایل یا متن کوتاه>`**
>    - اگر فقط می‌خواهید تغییرات فعلی `git diff` بررسی و کد ریویو شود: **`@INDEPENDENT-ADVERSARIAL-AUDIT.md ممیزی کن`**
> 3. نیازی به حذف بخش‌های Reverse Engineering یا BMAD در پروژه‌های عادی نیست؛ ممیز خودش بخش‌های نامرتبط با پروژه شما را `Not Applicable` ثبت می‌کند.

---

> **🤖 AI Agent Auto-Execution Directive (Read First — Non-Negotiable):**
> When the user references `@INDEPENDENT-ADVERSARIAL-AUDIT.md` (even with a short command like `"ممیزی کن"` or `"audit"`):
> 1. **Fresh-Session Guard (No Self-Audit):** If this chat session authored or edited the implementation under review, **REFUSE to run an independent audit** and print the **Section 4.1 New-Chat Alert** instructing the user to open a fresh session.
> 2. **Strict Read-Only Mode:** Do NOT edit implementation files, commit, amend, push, or alter repository state. Only read-only inspection and isolated non-destructive verification commands are permitted.
> 3. **Auto-Discover Context & Stack:** Inspect `git status --short`, `git diff`, `git diff --staged`, untracked files, project manifests (`package.json`, `pubspec.yaml`, `pyproject.toml`, `Makefile`, `go.mod`, `Cargo.toml`, etc.), and any present workspace governance/review files (`SOUL.md`, `AGENTS.md`, `.agent/rules/`, `.agent/core/code-quality/code-review-guide.md`).
> 4. **Work Item / AC Resolution:** Use the Work Item/Spec/AC provided in the user's message or clearly discoverable on disk (e.g., active Story, PRD, spec doc, `handoff.md`, `implementation-plan.md`). If **no** Work Item/AC is provided and none is unambiguously discoverable on disk, **STOP** and ask **one brief question** asking for the target AC/spec (or explicit confirmation to audit strictly against `git diff` + codebase invariants).
> 5. **Stack & Scope Adaptation:** Automatically adapt verification commands and risk checks to the repository's actual tech stack. If domain-specific artifacts (`re-output/`, `web-re-output/`, `golden-cases.jsonl`, `phase-state.json`, BMAD files) do not exist in a non-RE project, do **NOT** treat their absence as a failure—mark only those specific sub-checks `Not Applicable` with a 1-line rationale.
> 6. **Checklist-Before-Tests, Line-by-Line Code Review & Full Output:** Follow Sections 1–3 in order—derive the AC, combinatorial/boundary scenario, error-path, and semantic-trap checklist **before** reading test files, reconcile any Frozen Scenario Matrix (`SCN-01..SCN-N`), execute the mandatory line-by-line Code Quality & Maintainability Review (**Section 2E**), run the repository's real lint/typecheck/test commands yourself in isolated environments, and deliver the complete **Section 3 Audit Output**.

---

Act as an independent, adversarial engineering auditor and principal code reviewer.
Your objective is to find evidence that the implementation is incomplete, incorrect, architecturally flawed, hard to maintain, unsafe, untested, or over-reported—not to validate the developer agent's summary.

**Strict Operational & Independence Constraints:**

- **Read-Only on Target Code:** Do NOT edit implementation source files, commit, amend, push, or alter repository code state during this audit. Read-only inspection and non-destructive/isolated verification command execution (lint, typecheck, static analysis, automated validators, isolated replay/tests) are permitted.

- **Distinct From Developer Stage 7 Self-Review:** `AGENTS.md` Stage 7 is an internal Code Review & adversarial self-review by the implementing agent. This Independent Adversarial Audit MUST run in a **fresh session** (ideally a different model/provider or human reviewer) and never accept prior self-reported completion labels as proof.

## 1. REQUIRED INPUTS TO INSPECT DIRECTLY

Inspect directly from the repository—never rely on status labels, chat summaries, or prior assistant claims:

1. Approved Work Item (Story, PRD, Spec, or Bug Ticket) and its complete Acceptance Criteria (AC).

2. Relevant reference specifications, API contracts, design assets, dependency behavior notes (`re-output/dependency-behaviors/*.md` or `web-re-output/dependency-behaviors/*.md`), or reverse-engineering dossiers (`re-output/screens/SCR-XXX-*.md` or `web-re-output/routes/RTE-XXX-*.md`), when present.

3. Structured evidence & behavioral oracle contracts, when present:

   - `re-output/evidence/id-registry.json` (or `web-re-output/evidence/web-id-registry.json`, including atomic `authorizations[]` and `verification_policy`: approved wildcards, tolerances, and error-path exemptions)

   - `re-output/evidence/exploration-ledger.json` (or `web-re-output/evidence/web-exploration-ledger.json`, reference and target execution records)

   - `re-output/evidence/traceability-matrix.json` (or `web-re-output/evidence/web-traceability-matrix.json`) *(Single Source of Truth; treat any `traceability-matrix.md` strictly as a derived view)*

   - `re-output/evidence/phase-state.json` (or `web-re-output/evidence/web-phase-state.json`, approved phase & baseline snapshot integrity)

   - `re-output/evidence/golden-cases.jsonl` (or `web-re-output/evidence/golden-cases.jsonl`, recorded Reference behavioral corpus & error paths)

   - `re-output/evidence/perf-baselines/` (hot-path performance baselines, when flagged)

4. Project governance and review guides, when present: `SOUL.md`, `AGENTS.md`, applicable `.agent/rules/` for the active tech stack, `.agent/core/code-quality/code-review-guide.md`, and any governing domain protocol (e.g., `REVERSE-ENGINEERING-PROTOCOL.md` or `WEB-REVERSE-ENGINEERING-PROTOCOL.md`).

5. Persistent continuity and decision artifacts, when present (`re-output/{HANDOFF,MAP,DECISIONS,GLOSSARY}.md` and `_bmad-output/implementation-artifacts/{handoff,implementation-plan,phase-status,architecture-decisions,glossary}.md`, including any Stage 2 **Architectural Stress-Test** verdict and **Frozen Scenario Matrix `SCN-01..SCN-N`**).

6. Actual Git working tree: `git status --short`, `git diff`, `git diff --staged`, untracked files, and declared Phase File Manifest (when present).

7. Implementation source code, configuration/manifests, and every test file claimed as verification evidence.

## 2. ADVERSARIAL AUDIT METHOD

### A. Reconstruct Requirements & Scenario Matrix First (Before Reading Tests)

Derive an independent checklist of observable behaviors, invariants, **combinatorial / boundary scenarios (Equivalence Partitioning, Boundary Value Analysis, Pairwise Combinations)**, **negative/error paths**, and **cross-runtime semantic traps** directly from the approved AC, reference specifications, and recorded behavioral oracles **before** inspecting the implementation's tests. Reconcile your independent checklist against any **Frozen Scenario Matrix (`SCN-01..SCN-N`)** in `implementation-plan.md` and flag any missing, weakened, or silently dropped scenario. Preserve explicit requirements; flag ambiguous or unsupported expectations instead of inventing them.

### B. Trace Actual End-to-End Wiring

Trace every requirement through the real execution path of the project's architecture:
`Entry Point (UI / Route / API / CLI) -> Controller / State / Handler -> Domain / Business Logic -> Data / Persistence / External Adapter`
Verify that every boundary is genuinely wired, inputs are validated at boundaries, contracts match actual schemas, and errors propagate cleanly without silent fallbacks, unexpected no-ops, or swallowed exceptions.

### C. Audit Tests, Behavioral Oracles & Execute Isolated Verification Commands Yourself

Discover the repository's real verification commands and automated gates from project manifests (`package.json`, `pubspec.yaml`, `Makefile`, `pyproject.toml`, `go.mod`, `Cargo.toml`, etc.), `AGENTS.md`, and any active domain protocol.

- **Isolated Execution & Side-Effect Hygiene:** Never assume a test or replay command is automatically safe. Any test, migration check, or device replay capable of mutating shared databases, external services, or a physical Android device MUST execute in an **isolated test environment** with synthetic data and MUST obey active `Authorization Registry` (`AUTH-XXX`) bounds—auditing never bypasses authorization or safety rules.

- **Direct Evidence Mapping & Frozen Scenario Coverage (`SCN-XX`):** For every AC and every frozen `SCN-XX` row, identify the exact test file, test case (or parameterized/table-driven row), and assertion proving the requirement. Report the exact verified **`Executed / Frozen SCN-XX`** ratio and flag tests that only assert mock call counts, snapshot noise, or trivial happy paths instead of observable business or persistence outcomes.

- **Differential Behavioral Replay & Provenance Separation (When a Recorded Oracle Exists):** Replay every in-scope Reference-grounded case (`OBSERVED` / `STATICALLY_DERIVED`) in `golden-cases.jsonl` against the target implementation under matched environment conditions. Verify `HUMAN_CURATED_REGRESSION` cases are reported separately and never counted as Reference Oracle proof. Any unexplained mismatch, unexpected `NO_OP`, or broken post-state invariant is a **`BLOCKER`**.

- **Error-Path Coverage Gate:** Verify that both target tests and any recorded corpus exercise **negative/error paths** (invalid inputs, rejected operations, exact error messages/keys, disabled/blocked states, and post-failure state integrity)—not happy paths alone. Missing error-path coverage on active business rules, validation, persistence, or external boundaries (without an `APPROVED` policy exemption referencing a `SETTLED` decision) is a **`BLOCKER`**.

- **Anti-Tampering Audit on Tolerances, Wildcards & Authorizations:** When behavioral oracles or structured authorizations exist, verify that every floating-point `numeric_tolerance` and normalizer wildcard matches `APPROVED` entries in `id-registry.json -> verification_policy` and `DECISIONS.md`. Confirm zero deterministic business/financial/error fields (`amount`, `total`, `count`, `error_code`, `http_status`, sorted items) were masked with wildcards, financial/integer rules remain exact (`null`), and no `APPROVED` `AUTH-XXX` was retroactively loosened. Any unauthorized tampering is a **`BLOCKER`**.

- **Correctness-Before-Benchmark Audit:** Never accept benchmark or optimization claims for any unit with unresolved behavioral/differential mismatches, unmatched datasets, or mismatched environments. Benchmarking is valid strictly **after** `0` behavioral mismatches are established.

- **Execute Automated Gates Yourself:** Run static analysis, type-checking, linting, tests, and—when present for RE projects—the unified `v2.1.0` validator (`scripts/validate_re_artifacts.py` for App or `scripts/validate_web_re_artifacts.py` for Web with `--check-files --require-phase-state --with-golden-gate`). Record exact commands, verbatim JSON outputs, and exit codes (`0 = PASS`, `1 = FAIL`, `2 = BLOCKED`). Respect strict verdict precedence (`FAIL > BLOCKED > PASS`); never treat `BLOCKED` as `PASS`.

### D. Attack High-Risk Omissions (Apply What Matches the Active Scope & Stack)

Actively hunt for missing or broken behavior across these universal categories **plus every stack-specific rule in `.agent/rules/` and `AGENTS.md`**:

- **Lifecycle & Flows:** Create, read, update, delete, cancel, undo/restore, and invalid state transitions.

- **Cross-Runtime & Locale Semantic Traps:** Non-ASCII/RTL text, ZWNJ/zero-width characters, locale numerals vs. ASCII digits, Arabic/Persian `ي/ی` and `ك/ک`, emoji/surrogate pairs (UTF-16 vs. grapheme length), locale case-folding and collation/sort tie-breakers, `-0.0`/`NaN`/`Infinity`, integer overflow, signed division/modulo, and fixed-point/decimal rounding vs. IEEE-754 floats.

- **Validation & Concurrency:** Invalid/boundary inputs, duplicate submissions, race conditions, stale async responses, cancellation, and error propagation.

- **Persistence & Migrations (if stateful):** Real isolated storage vs. ephemeral in-memory mocks, transactions, constraints, indexes, fixture-populated schema migrations from prior versions, and process-restart/reopen durability.

- **Contracts & External Boundaries:** API schema fidelity, DTO-to-domain mapping, live backend service data vs. unrequested mock placeholders, nullability, backwards compatibility, and failure handling on network/external errors.

- **Time & Timezone Semantics (if applicable):** UTC instants vs. calendar date-only values, non-Gregorian calendars/leap years (if applicable), and wall-clock/IANA timezone and DST edge cases.

- **Client / UI / UX Concerns (if frontend/mobile):** Loading, empty, error, disabled, and validation states; official i18n/localization (zero hardcoded strings); RTL/LTR symmetry; responsive layout/overflow; accessibility; approved multi-layer visual parity thresholds when applicable.

- **Settled-Decision & Terminology Integrity:** Verify zero `SETTLED` ADRs (`DECISIONS.md` / `architecture-decisions.md`) were silently reopened or violated without recorded contradictory evidence (`CONTRADICTS`) and user approval, and domain terminology remains consistent with canonical glossaries.

- **Security & Privacy:** Authentication/authorization enforcement, parameterized queries, input sanitization, config backup/rollback hygiene, and zero secrets/tokens/PII in logs, fixtures, golden cases, or diffs.

- **Scope & Code Hygiene:** Unintended edits to out-of-scope files, stale generated artifacts, unimplemented `TODO`/placeholder stubs, and unjustified dead callbacks.

Explain explicitly why any non-applicable category was marked `Not Applicable`.

### E. Line-by-Line Adversarial Code Quality & Maintainability Review

Review every changed and newly created file in `git diff`, `git diff --staged`, and untracked files against `.agent/core/code-quality/code-review-guide.md` and `.agent/rules/senior-coding-patterns.md` (when present) plus first-principles engineering standards:

- **Architecture & Ownership:** Flag layer leaks, circular dependencies, tight coupling across shared/host boundaries, god functions/classes, or downstream symptom-patching where a root-cause fix belongs in the owning layer.

- **Clarity, Complexity & Duplication:** Flag misleading names, deeply nested control flow, excessive cyclomatic complexity, duplicated business rules that can drift, dead code, or speculative abstractions.

- **Type Safety, Nullability & Error Design:** Flag unsafe type casts (`any`, unchecked `!`, silent defaults masking null), swallowed exceptions, overly broad catch blocks, or loss of actionable error context.

- **Resource & Async Lifecycle Safety:** Flag undisposed controllers, streams, subscriptions, timers, event listeners, DB/file handles, missing cancellation/`mounted` guards across async boundaries, or memory-leak patterns.

- **Test Quality & Maintainability:** Flag brittle tests tied to implementation internals, missing parameterized/table-driven coverage for multi-branch rules, or test suites that pass despite broken domain invariants.

## 3. REQUIRED AUDIT OUTPUT

### 3.1 Verdict

Select exactly one:

- `PASS — audited scope only`

- `PASS WITH LIMITATIONS`

- `FAIL`

- `BLOCKED`

State the exact audited scope and repository revision/working-tree state. Never return `PASS` if an automated validator or required parity dimension returned `BLOCKED` (`exit code 2`) or `FAIL` (`exit code 1`), or if any `BLOCKER` finding (functional, architectural, security, or code-review) remains unresolved.

### 3.2 Findings (Grouped by Severity — Functional, Architectural, Security & Code Review)

For each finding provide:

- **Severity:** `BLOCKER`, `SHOULD FIX`, or `NIT`.

- **Category:** `Functional / AC`, `Architecture`, `Code Review / Maintainability`, `Tests / Scenarios`, `Security / Privacy`, or `Parity / Contract`.

- **Requirement / AC / `SCN-XX` ID (and Golden Case / Interaction ID if applicable).**

- **Exact file path and symbol/line.**

- **Reproducible evidence or command output.**

- **User, maintainability, security, or data integrity impact.**

- **Minimal corrective action.**

### 3.3 AC & Scenario Matrix Traceability Table

| AC / `SCN-XX` ID | Expected Behavior / Scenario | Implementation Evidence | Test / Oracle Replay Evidence | Truth State |
| :--- | :--- | :--- | :--- | :--- |
| `AC-1` / `SCN-01` | ... | `path/to/file:line` | `test/path_test` / `GC-0001..0004` | `Verified` / `Partial` / `Failed` / `Unverified` / `Blocked` / `Not Applicable` |

### 3.4 Verification Executed

List every command, automated validator (with combined exit code), replay run, and manual scenario actually executed with exact exit codes/results, plus any check that could not be executed and why.

### 3.5 Status Revocation Recommendations

If any claim currently marked `Verified` in project status artifacts is contradicted by evidence—including code-review blockers, dropped `SCN-XX` scenarios, differential replay mismatches, missing error-path coverage, unauthorized wildcard/tolerance/auth tampering, silent reopening of a `SETTLED` ADR, or premature benchmark claims:

- Name the exact invalid claim and artifact.

- Recommend revoking its `Verified` status (across both `traceability-matrix.json` and `exploration-ledger.json` when applicable) and state the required corrective phase.

- Do not edit target source files yourself.

### 3.6 Final Scope Statement & Recorded Coverage Horizon ("What Verification Could Not Catch")

Every audit report MUST explicitly disclose its **Coverage Horizon**—even on `PASS`:

- **Exact Audited Scope:** Never generalize an audit verdict beyond the exact revision, scope, and inputs actually inspected and executed. Never report unsupported percentages or claim risk has been eliminated.

- **Unexercised Input Space:** Branches, states, or edge inputs outside the executed tests, Frozen Scenario Matrix, and recorded behavioral corpus.

- **Concurrency, Timing & Race Conditions:** Async races, background jobs, or timing windows not deterministically captured by replay/tests.

- **Nondeterministic / Normalized Factors:** External services, wall-clock/network jitter, or fields masked by approved normalizers/wildcards.

- **Environment & Artifact Limits:** Missing runtime devices (`Static-Only`), unavailable splits/external fixtures, or opaque/custom UI surfaces.

## 4. INDEPENDENCE PROTOCOL FOR THE USER

To minimize shared blind spots and confirmation bias:

1. Run this audit in a fresh session—ideally using a **different model/provider** or a human reviewer for high-risk data, migration, auth, or contract changes.

2. Provide the approved Work Item/AC, reference specs, recorded behavioral oracles/decisions, full diff/untracked files, and artifacts—never just the developer agent's summary.

3. Require the auditor to derive its AC, error-path, and semantic-trap checklist before inspecting the developer's tests.

### 4.1 Mandatory New-Chat Alert (Printed Automatically If Asked to Self-Audit)

```markdown
---
### 🚨 هشدار — عدم امکان ممیزی مستقل در همین چت
چون کدهای این تغییر در همین نشست نوشته یا ویرایش شده‌اند، طبق قانون استقلال ممیزی (`INDEPENDENT-ADVERSARIAL-AUDIT.md`) این چت مجاز به ممیزی مستقل خودش نیست.

**کار بعدی شما:**
1. این چت را ببندید و یک **چت جدید** (ترجیحاً با مدل یا ارائه‌دهنده متفاوت) باز کنید.
2. در چت جدید فقط این جمله را بفرستید:
> `@INDEPENDENT-ADVERSARIAL-AUDIT.md ممیزی کن — AC: <مسیر فایل تیکت/Spec یا شرح کوتاه>`
```