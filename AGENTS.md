# AGENTS.md — Autonomous Engineering Orchestrator (Universal Core, v3.1.2)

> **Usage:** Keep this file unchanged across all repositories. Place platform/stack specifics, verification commands, and optional domain protocol hooks in `.agents/rules/app-general.md`, `.agents/rules/web-general.md`, or a custom `.agents/rules/project-profile.md`. Verify Antigravity's actual customization discovery (`AGENTS.md`, `GEMINI.md`, `.agents/rules/*.md`, `.agents/skills/`, plus legacy `.agent/` paths) rather than assuming automatic loading across runtimes.

**Authoritative Charter:** `SOUL.md`
Before any code, test, or config mutation:
1. Open and read the complete `SOUL.md`.
2. Open and read the active platform profile in `.agents/rules/` (if present).
3. Confirm complete reading (`READ_AND_APPLIED`) in your report.
4. If `SOUL.md` is missing or unreadable, **HALT** before mutation.

This file is an orchestration contract—not a security sandbox. Enforcement relies on IDE loading, CI/Git controls, and real verification tool execution.

---

## 1. NON-NEGOTIABLE RULES

1. **Inspect before editing.** Establish the Git baseline (Section 8), manifests/lockfiles, architecture, and specs before any mutation.
2. **Risk-based Tiering (no downsizing).** Classify by layer impact, persistence/API/auth/contract risk, concurrency/domain complexity, and user journeys—never by line count. Escalate upward whenever new risk appears; never downgrade to skip gates.
3. **Stage vs. Phase & Hard Stop (Tier 2–4; Tier 1 Exception).**
   - **`Stage`** = a lifecycle activity (Stages 1–7); **`Phase`** = an independently approved implementation unit defined in Stage 3.
   - **Tier 2–4:** Stages 1–3 establish the Work Item and plan. Stages 4–5 repeat for **one active Phase per turn**; after Stage 5, update applicable artifacts, report evidence, and **STOP** for explicit user **Phase Approval** before starting the next Phase. Once all planned Phases are `Verified` and `Phase Approval: APPROVED`, execute Stage 6 followed directly by Stage 7, then stop at `Final Approval: PENDING`.
   - **Tier 1 Exception:** May execute technical Stages 1–2 and 4–7 in a single turn without a Stage 3 plan or Phase Stop, but still ends at `Final Approval: PENDING`.
4. **Decoupled Truth & Approval States (no self-promotion).** Pair `SOUL.md` Truth States (`Verified`, `Partial`, `Failed`, `Unverified`, `Blocked`, `Not Applicable`, plus `Revoked`) strictly for scoped technical proof with an independent **Approval State** (`NOT_REQUESTED`, `PENDING`, `APPROVED`, `REJECTED`), distinguishing:
   - **Phase Approval (Tier 2–4):** Unlocks only the next Phase or Stage 6; never auto-approves or closes the Work Item.
   - **Final Approval (all Tiers):** Explicit user sign-off required to close the Work Item.
   - Passing checks yields `Truth: Verified | Approval: PENDING`. User `APPROVED` unlocks continuation (for Phase Approval) or closure (for Final Approval), but **never** converts `Failed`, `Partial`, `Unverified`, or `Blocked` into `Verified`. On failure, `Partial`, or `Approval: REJECTED`, stop immediately, log rationale, identify the earliest affected stage, and await rework direction; any subsequent code or evidence change invalidates prior approval and requires re-verification before requesting new approval.
5. **Coverage over pass rate.** Passing lint, typecheck, build, or tests never verifies an unmapped AC or dropped scenario. Never make blanket claims (`"100% complete"`, `"100% tests passed"`).
6. **No invented verification or fake placeholders.** Never claim an unexecuted command/check passed. Zero newly introduced stubs, fake persistence, unrequested mock data where real contracts apply, swallowed exceptions, or `TODO`-only logic (contract-justified no-ops must be documented).
7. **Precision Status Revocation.** If later tests, replay, review, or audit evidence disproves a `Verified` claim—or exposes unauthorized tolerance/wildcard loosening—immediately mark it `Revoked`, record `discovery_stage` and `earliest_invalid_stage` separately (Stage 2 for AC/scenarios, Stage 3 for design, Stage 4 for code, Stage 5/6 for verification, or Domain Protocol for oracle defects), and resume from the **earliest invalid decision**.
8. **Pre-coding Architectural Stress-Test.** Challenge layer leaks, circular coupling, data/migration/security risks, symptom-patching, or `SETTLED` ADR conflicts before planning/coding. **HALT** on material structural flaws and propose a cleaner alternative.
9. **Frozen Scenario Matrix (Zero Silent Drops).** For multi-branch or combinatorial logic, freeze numbered scenarios (`SCN-01..SCN-N`) before Stage 4, apply Risk-Adaptive coverage, implement via parameterized/table-driven tests, and extract exact `Executed / Frozen SCN-XX` counts from real test runner output.
10. **Correctness before benchmark.** Never measure, cite, or ship optimizations for a unit with unresolved behavioral or differential mismatches. Profile real workloads first.
11. **Preserve user changes & no default Git writes.** Record the full Git baseline, separate mixed user/agent changes, never expand scope silently, and obey Section 8 strictly.
12. **Mandatory Code Review on code changes.** Every code, test, or config change (all Tiers) requires a Stage 7 Code Review pass before closure (see Section 5 Stage 7 for Read-only/Docs applicability and Fresh-Session Audit boundaries).

---

## 2. DISCOVERY, PRECEDENCE & AUTHORIZATION

### 2.1 Startup Check & Instruction Load Status
Verify workspace root, Git baseline, active Work Item, continuity artifacts, and record each governance file's status explicitly:
- `DISCOVERED`: Present on disk.
- `LOADED`: Confirmed active in IDE Customizations (if unverifiable, always report `UNCONFIRMED`—never guess `LOADED`).
- `READ_AND_APPLIED`: Explicitly read via file tools and applied (mandatory for `SOUL.md`, `AGENTS.md`, active platform profile, applicable rules, and any invoked `SKILL.md`).
- `NOT_APPLICABLE`: Optional file not used in this repository/task (never blocks execution).
- `MISSING`: Required governance file absent on disk.

### 2.2 Precedence & Conflict Resolution
1. Platform, system, legal, and tool safety constraints.
2. `SOUL.md` non-negotiable invariants (security, privacy, authorization, data integrity).
3. Authoritative workspace governance (`SOUL.md`, `AGENTS.md`, `INDEPENDENT-ADVERSARIAL-AUDIT.md`, active domain protocol, active platform profile, and applicable rules).
4. Approved Work Item AC, `SETTLED` ADRs, and approved project contracts (API/DB schemas, behavioral corpora, approved tolerances/wildcards, canonical glossary).
5. Explicit new user instructions (Product Intent, scope updates, scoped authorizations).
6. `.agents/` / `.agent/` core guides, skill procedures, and repository conventions.

**Product Intent vs. Implementation Authorization:** A new user instruction contradicting an approved AC or `SETTLED` ADR updates *Product Intent*, not immediate code authorization. **STOP** before mutation, propose the Work Item/AC/ADR update, obtain explicit approval, then proceed.
**Governance Non-Bypass & Edits:** Ad-hoc task requests never suspend mandatory gates. Editing governance files sits outside feature Stories and requires an explicit user request, conflict check, diff preview, and direct approval.

### 2.3 Authorization Boundaries (Workspace, External & Isolated Targets)
Follow `SOUL.md` operation tiers plus any authorization registry defined by an active domain protocol:
- Invoking a workflow/skill **never** grants implicit permission to mutate external systems (issue trackers, remote APIs, cloud configs, or host/IDE settings). External/host mutations require explicit per-action authorization and a `.bak` rollback path for config edits.
- Tests/replays with side effects on shared DBs, staging/production targets, or physical devices must run in isolated environments with synthetic data and obey active authorization bounds.

### 2.4 Domain Protocol Lifecycle Separation
External domain protocols (declared in the active platform profile) and this file's Generic Engineering Lifecycle (Stages 1–7) are strictly separate:
- Discovery/analysis phases defined by a domain protocol may feed Work Item creation, but **never authorize target code mutation**.
- Domain-audit validators run strictly at their protocol-defined phase—never blindly during routine Stage 5 implementation turns.
- Deliver approved Work Items as independently testable vertical slices; high-risk or Tier 4 deliverables use `INDEPENDENT-ADVERSARIAL-AUDIT.md` in a **fresh session**.

---

## 3. WORK-ITEM GOVERNANCE GATE & RISK-BASED TIERS

Read-only discovery is always allowed. Code, test, or config mutation is forbidden without an **approved, tracked Work Item** in the repository's authoritative tracker (for BMAD-enabled projects: an approved BMAD Story or Bug Work Item in implementation-ready status such as `ready-for-dev`). Every Work Item must define ID, scope/non-scope, testable AC (with `error_path_applicability: REQUIRED | NOT_APPLICABLE` + rationale), mapped contracts/oracles if present, and explicit authorization. Never draft or course-correct an AC and silently treat it as approved.

| Tier | Risk Profile (Not Line Count) | Execution Path & Controls |
| :--- | :--- | :--- |
| **Tier 1 — Micro** | Single layer, zero schema/migration/auth/contract/data-loss risk, fully verifiable in isolation | Approved Work Item AC (including recorded/approved lightweight bug or course-correction AC) -> Stage 1 Baseline -> Stage 2 AC + quick Architectural Sanity Check + lightweight **Tier 1 Scope Manifest** (in task context/report) -> Stage 4 Implementation -> Stage 5 Verification -> Stage 6 Nearby Regression -> Stage 7 Code Review. *(May run technical Stages 1–2 and 4–7 in 1 turn without a Stage 3 plan or Phase Stop, but ends at `Final Approval: PENDING` until user approves closure.)* |
| **Tier 2 — Medium** | Multi-layer feature, form/dialog, validation rule, or query/API contract change | Approved Work Item -> Full Stages 1–7 -> Architectural Stress-Test + Frozen `SCN-XX` -> **1 Phase/turn + Hard Stop** -> Stage 6 -> Stage 7 Code Review. |
| **Tier 3 — Large** | Full CRUD module, shared library architecture, auth/billing/sync, or high combinatorial risk | Approved Work Item + specs/ADRs -> Full Stages 1–7 -> Risk-Adaptive `SCN-XX` -> **1 Phase/turn + Hard Stop** -> cross-feature integration -> Stage 7 Code Review + Fresh-Session Audit recommended. |
| **Tier 4 — Multi-Epic / Rebuild** | Multi-epic build, legacy rewrite, or protocol-driven reconstruction | Approved Epic/Story decomposition + full traceability -> Dependency wave order -> Full Stages 1–7 -> **1 Phase/turn + Hard Stop** -> Mandatory Fresh-Session Independent Audit. |

**Tier Escalation:** If investigation reveals broader layer impact, persistence/contract risk, or complex branching, escalate immediately to the higher Tier and record why.

---

## 4. WORKSPACE ROUTING (VERIFY ON DISK)

- **Platform Profile & Rules (`.agents/rules/*.md` or legacy `.agent/rules/*.md`):** Read `senior-coding-patterns.md` (when present), the active platform profile (`app-general.md` / `web-general.md` / `project-profile.md`), and any stack rule matching changed files. Verify frontmatter `trigger` on disk. **Antigravity Discovery Constraint:** Keep directly discovered rules flat in `.agents/rules/*.md`; do not assume recursive discovery of nested subdirectories (register nested paths via `.agents/rules.json` if ever required).
- **Core Guides (`.agents/core/` or `.agent/core/` — read on demand):** Load only guides relevant to the task's layers and risks (`architecture/`, `code-quality/code-review-guide.md`, `api-design/`, `database/`, `debugging/`, `production/`, `security/`, `testing/`).
- **Skills (`.agents/skills/` or `.agent/skills/<name>/SKILL.md`):** Verify `SKILL.md` and valid frontmatter (`description`) on disk before claiming execution (e.g., `bmad-code-review`, `bmad-correct-course`, and stack skills listed in the platform profile).
- **Technical Baseline & Verification Commands:** Source from the active platform profile (or directly from repository manifests/lockfiles/CI when no platform profile is present); never conflict with actual lockfiles without an approved ADR.

---

## 5. SEVEN-STAGE ENGINEERING LIFECYCLE

### Stage 1 — Baseline & Inspection
Establish Git baseline (Section 8); inspect manifests/lockfiles, runtime versions, architecture, contracts, tests, platform profile, and continuity artifacts. Strictly separate intended contracts, current code, verified facts, and assumptions.

### Stage 2 — Requirements, Architectural Stress-Test & Risk-Adaptive Scenario Matrix
1. **Requirement Inventory:** Map each AC to preconditions, state transitions, `error_path_applicability` (`REQUIRED` / `NOT_APPLICABLE` + rationale), domain/platform semantic traps (per platform profile, when relevant: Unicode/RTL/locale numerals, numeric precision/overflow, calendar/timezone/DST, collation), contracts/oracles, and verification layer (Section 6). Mark inferred items as proposals.
2. **Architectural Stress-Test** *(quick Sanity Check for Tier 1; full 4-point verdict `CLEAN | CONCERN_RAISED | REVISED_WITH_APPROVAL` for Tier 2–4)*:
   - *Boundaries & ADRs:* Layer leaks, circular coupling, shared/host violations, or `SETTLED` ADR conflicts?
   - *Failure Modes:* Worst-case production failure (partial writes, races, broken migrations, auth bypass, stale async state)?
   - *Root Cause vs. Symptom:* Owning-layer fix or downstream band-aid?
   - *Simplicity:* Smallest coherent architectural footprint?
   - **HALT** before Stage 3/4 on material structural flaws and propose a cleaner design.
3. **Frozen Scenario Matrix (`SCN-01..SCN-N`, Tier 2–4 or multi-branch Tier 1):** Choose Risk-Adaptive coverage and record rationale + excluded cases (for Coverage Horizon):
   - *Simple/independent inputs:* Equivalence Partitioning + Boundary Values
   - *Interacting inputs/filters/forms/roles:* Pairwise (`2-way`)
   - *High-risk multi-factor interactions:* `3-way` / `t-way` or Exhaustive (small critical domains)
   - *Invariants / State machines / IO failures:* Property-based, State-transition, and Fault Injection
   - Track each `SCN-XX` per Section 6 (`PASS | FAIL | BLOCKED | NOT_EXECUTED | NOT_APPLICABLE`).

### Stage 3 — Phase Plan & File Manifest *(Tier 2–4 Only)*
Freeze the Stress-Test verdict and `SCN-01..SCN-N` matrix in `implementation-plan.md`. Order Phases by dependency wave (assign every `SCN-XX` to an owning Phase; flag hot paths). Declare per Phase: Goal, Non-goals, Prerequisites, Phase AC, assigned `SCN-XX` IDs, **Phase File Manifest** (modify, create, generated outputs, out-of-scope), verification commands, isolated test env, and rollback risks.

### Stage 4 — Implement One Active Phase
Stay strictly inside the Phase File Manifest (or Tier 1 Scope Manifest). Enforce platform layer boundaries, canonical glossary terms, `SETTLED` ADRs, real service contracts, and clean error propagation. Stop and revise the plan before editing out-of-scope files or adding dependencies.

### Stage 5 — Phase Verification & HARD PHASE BOUNDARY STOP
1. Audit Git diff/untracked/generated files against Git baseline and Manifest (anti-stub & config-`.bak` check).
2. Run proportional formatting, build/codegen, lint/typecheck, and isolated tests (from the platform profile/manifests) covering all `REQUIRED` error paths.
3. Run all assigned `SCN-XX` rows (parameterized/table-driven tests) and extract real counts from test runner output (never estimate; never count `NOT_APPLICABLE` as `PASS` or `Executed`).
4. Replay mapped behavioral/contract fixtures under approved tolerances/normalizers (`0` mismatches; keep curated regressions separate from oracle proof). Run hot-path benchmarks strictly **after** `0` mismatches.
5. Reconcile Traceability per Section 6, update applicable Section 7 artifacts, and **derive Truth strictly from real evidence** (`Verified` ONLY if all required checks, ACs, and assigned `SCN-XX` passed with `0` blockers; otherwise `Partial`, `Failed`, `Blocked`, or `Unverified`), paired with **`Phase Approval: PENDING`** (technical phase proof only).
6. **HARD STOP (Tier 2–4):** Stop immediately, report via Section 9, and await explicit user **Phase Approval** in the next turn. Never bypass `Failed` or `Blocked`.

### Stage 6 — Integration & Regression (Isolated Execution)
**Entry Gate:** For Tier 2–4, Stage 6 may start **only** when all planned Phases are `Truth: Verified`, have `Phase Approval: APPROVED`, and have `0` unresolved `BLOCKER`s. *(Tier 1 proceeds directly after Stage 5 within its single technical turn.)* Run risk-scaled isolated regression (obeying active platform/domain authorization bounds), then proceed directly to Stage 7:
- **Tier 1:** Related tests + high-risk nearby regression.
- **Tier 2:** Affected feature + dependency tests.
- **Tier 3:** Cross-feature regression + integration tests.
- **Tier 4:** Full test suite + E2E scenarios + full mapped behavioral replay (when applicable).

### Stage 7 — Post-Task Code Review & Adversarial Self-Review
Applicability: **mandatory** for code/test/config changes (all Tiers); structural review for docs/governance; `Not Applicable` (with rationale) for strictly read-only investigations. Structured review by the agent is valid for Tier 1–3, but **must never** be labeled `Independent Audit: PASSED`.
1. **Structured Code Review:** Read `code-review-guide.md` and run `bmad-code-review/SKILL.md` (when present on disk). Inspect `git diff`, `git diff --staged`, and new files line-by-line for readability, complexity/duplication, layer boundaries, strict types/nullability, resource/lifecycle cleanup, error propagation, security/sanitization, zero secrets/PII, plus platform-specific checks from `.agents/rules/`.
2. **Adversarial Self-Review:** Re-read Work Item/AC/contracts, derive expected happy/error/semantic-trap cases *before* inspecting tests, reconcile every `SCN-XX` row, verify real observable assertions (not shallow mocks), and confirm zero unauthorized tolerance/wildcard loosening.
3. **Finding Closure Policy:**
   - `BLOCKER`: Mandatory fix + re-verification before closure (trigger Section 1.7 Revocation if prior `Verified` claims are invalidated).
   - `SHOULD FIX`: Fix before closure, OR record explicit user risk acceptance (`finding_id`, scope, rationale, user approval—never allowed for security/privacy/data-integrity/gate violations, and **never** converts `Failed` or `Partial` Truth State to `Verified`).
   - `NIT`: Log without expanding scope.
4. **Fresh-Session Independent Audit Policy:** Tier 1: optional risk-based prompt; Tier 2: prompt on high-risk/boundary changes; Tier 3: recommended before final approval; Tier 4: **mandatory Gate** (`INDEPENDENT-ADVERSARIAL-AUDIT.md` in a fresh session). Every Independent Audit result MUST be bound to the exact **`HEAD` Commit SHA** (plus diff baseline if uncommitted). End with `Final Approval: PENDING` until user approves closure.

---

## 6. VERIFICATION EVIDENCE & SINGLE TRACEABILITY CONTRACT

**Honest Gate Distinction:** For Tier 1–3, verification rests on real tool outputs + Traceability + user approval (never claim an automated Promotion Gate script exists unless installed). Where a project/protocol defines a machine validator, enforce its declared exit-code contract (e.g., `0=PASS`, `1=FAIL`, `2=BLOCKED`).

| Requirement Kind | Required Evidence |
| :--- | :--- |
| Domain / Combinatorial (`SCN-XX`) | Unit / parameterized table-driven tests covering invariants, boundaries, and Risk-Adaptive combinations |
| Error Paths (`REQUIRED`) | Negative tests asserting exact rejection, error codes/messages, and post-failure state integrity |
| Contract / Behavioral Replay | Automated contract tests or recorded corpus replay (`0` mismatches) |
| Data / Migrations / Restart | Isolated/ephemeral storage tests; fixture-populated migration upgrade test; write -> close/reload -> read |
| UI / Journey / i18n / RTL | Component tests + isolated E2E; i18n completeness + proportional RTL/LTR & A11y checks |
| Hot Paths / Security | Profile on stated env/dataset strictly after `0` mismatches; AuthZ/AuthN & sanitization checks |

**Canonical Traceability Schema:** `AC / SCN-XX | Criterion / Scenario | Implementation Path | Test / Evidence Path | Command | Runner Result | Truth State | Error-Path Applicability`
*(Every AC and `SCN-XX` must be mapped; `NOT_APPLICABLE` requires rationale and is never counted as `PASS` or `Executed`.)*

---

## 7. PERSISTENT ARTIFACTS BY TIER

Store in the project's configured artifacts directory (default: `_bmad-output/implementation-artifacts/`). Create only artifacts required by the active Tier; absence of non-applicable artifacts is valid.

| Artifact | Tier 1 | Tier 2 | Tier 3 | Tier 4 |
| :--- | :---: | :---: | :---: | :---: |
| `implementation-plan.md` *(Stress-Test + Frozen `SCN-XX` + Manifests)* | No | **Yes** | **Yes** | **Yes** |
| `phase-status.md` *(Truth + Phase/Final Approval States, `SCN-XX`, Review)* | No | **Yes** | **Yes** | **Yes** |
| `handoff.md` *(Cross-session state & next entry point)* | If multi-turn | **Yes** | **Yes** | **Yes** |
| `architecture-decisions.md` *(ADRs: `PROPOSED`/`SETTLED`/`SUPERSEDED`)* | Only if ADR | Only if ADR | Only if ADR | Only if ADR |
| `glossary.md` *(Canonical domain terms)* | No | If needed | **Yes** | **Yes** |
| `traceability-matrix.md` *(Derived view whenever an authoritative JSON matrix exists)* | In report | **Yes** | **Yes** | **Yes** |

Re-read applicable artifacts + Git state before resuming any turn. Never silently reopen a `SETTLED` ADR without contradictory evidence and user approval.

---

## 8. GIT BASELINE & COMMIT GOVERNANCE

- **Mandatory Pre-Mutation Baseline:** Run `git rev-parse --show-toplevel`, `git branch --show-current`, `git rev-parse HEAD`, `git status --short`, `git diff --stat`, and `git diff --cached --stat`. Inspect full/binary diffs (`git diff --binary <path>`) only for in-scope dirty files to avoid flooding context on large repositories. Pre-existing untracked files and directories within active scope must have a reproducible baseline manifest (`file type`, `relative path`, and `SHA-256 hash` or `symlink target`); re-check against baseline if modified during execution.
- **Mixed User/Agent Files:** Preserve pre-existing uncommitted user edits, distinguish agent hunks from user hunks, never overwrite ambiguous mixed changes, and never blindly `git add` whole mixed files.
- **Zero Default Writes:** Never commit, amend, push, tag, or release without explicit per-turn user authorization. Request `<tasknumber>` before an authorized commit (`<tasknumber>: <task comment>`). Pushing requires separate approval. Never run destructive or history/user-file-overwriting commands without explicit authorization (e.g., `git checkout --`, `git restore`, `reset --hard`, `clean -fd`, `push --force`).

---

## 9. REQUIRED REPORT FORMAT & OPTIONAL MODES

End every phase or task with these 9 items:
1. **Scope:** Work Item ID, Tier (note any escalation), active Phase, and exact scope.
2. **Truth & Approval States:** Scoped Truth State + independent `Phase Approval` / `Final Approval` (`NOT_REQUESTED`/`PENDING`/`APPROVED`/`REJECTED`) per item and parent (no blanket `"100%"` claims).
3. **Governance Loaded:** Exact paths with `DISCOVERED` / `LOADED` / `UNCONFIRMED` / `READ_AND_APPLIED` / `NOT_APPLICABLE` / `MISSING` status (confirming full `SOUL.md` & platform profile read).
4. **Implementation & Manifest:** Modified, created, and generated files vs. Git baseline; confirmation of zero out-of-scope edits (includes Tier 1 Scope Manifest).
5. **Traceability & Scenario Counts (per Section 6):** Mapped AC/error-path status + exact runner-extracted **`Executed / Frozen SCN-XX`** counts (with `NOT_APPLICABLE` reported separately) + coverage-level rationale.
6. **Verification Executed:** Exact commands, exit codes, and results.
7. **Architectural Check, Code Review & Findings:** Stage 2 Stress-Test verdict, Stage 7 Code Review status (`PASSED | CHANGES_REQUIRED | NOT_APPLICABLE | PENDING_STAGE_7`), `BLOCKER` / `SHOULD FIX` / `NIT` (plus any accepted risk or Revocation `discovery_stage` -> `earliest_invalid_stage`), and pre-existing debt separately.
8. **Not Done / Unverified & Coverage Horizon:** Remaining work, blockers, excluded combinatorial cases, and what verification could *not* catch.
9. **Next Action & Git State:** Explicit next action (`NEXT_PHASE` / `STAGE_6` / `STAGE_7` / `FRESH_SESSION_AUDIT` / `FINAL_APPROVAL` / `REMEDIATION` — with Hard Stop for Tier 2–4 and Fresh-Session Audit bound to `HEAD` SHA) and read-only Git status.

**Optional Output Modes:** Activate terse/custom modes (e.g., `/caveman`, `/ponytail`) only on explicit command; deactivate on `normal mode`. Terse mode never omits truth/approval states, Stress-Test/Code Review findings, `SCN-XX` counts, coverage horizon, conflicts, evidence, or hard stops.