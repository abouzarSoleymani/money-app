---
trigger: always_on
description: Senior engineering coding standards for naming, control flow, boundaries, structured errors, and maintainable atomic diffs.
---
# 7 Coding Patterns from Senior Engineers

> **The Meta Pattern: Reduce Surprise**
> Great code does not show how clever you are; it gives the next engineer fewer reasons to guess and reduces the mental load required to make changes safely.

---

## 1. Return Early (Guard Clauses)
- **Problem:** Deeply nested `if/else` mazes hide the main logic and complicate debugging.
- **Solution:** Validate inputs and handle failure/exit paths first via early `return` or `throw`.
- **Rule:** Clear failure paths upfront so the happy path remains flat and readable.

## 2. Name the Business Meaning, Not the Technical Accident
- **Problem:** Generic identifiers (`data`, `result`, `item`, `payload`, `isValid`) force readers to reverse-engineer intent.
- **Solution:** Name variables, functions, and types after the business domain (`recurrenceRule`, `isOverdue`, `tasksEligibleForSync`).
- **Rule:** Give explicit, risk-revealing names to domain concepts.

## 3. Put Boundaries Around External Chaos
- **Problem:** Letting database schemas, third-party SDK types, or external API payloads leak into core business logic or UI components.
- **Solution:** Enforce an Adapter/Mapper boundary converting external structures (e.g., Drift rows, DTOs) into owned domain models.
- **Rule:** Never let external storage engines or third-party contracts define the shape of your internal domain.

## 4. Make Invalid States Unrepresentable
- **Problem:** Loose models filled with nullable/optional fields (`id?`, `error?`, `data?`) force defensive checks across every caller.
- **Solution:** Model mutually exclusive states explicitly using Dart 3 `sealed class` hierarchies or discriminated unions (e.g., `DraftTask` vs. `PersistedTask`).
- **Rule:** Design types so invalid state combinations fail at compile time.

## 5. Separate Decisions From Actions
- **Problem:** Tangling business rules with side effects (DB writes, network I/O, notifications) makes unit testing slow and mock-heavy.
- **Solution:** Extract decision logic into deterministic Pure Functions (e.g., `computeNextOccurrence(rule, now, tz)`), and pass results to the orchestrator/repository executing side effects.
- **Rule:** Decisions must be unit-testable in isolation without mocking infrastructure.

## 6. Make Errors Useful to the Next Person
- **Problem:** Throwing vague strings ("Something went wrong") or forcing UI code to parse human-readable messages for control flow.
- **Solution:**
    - Use typed, machine-readable domain failures/error codes.
    - Attach safe, non-sensitive diagnostic context to logs without exposing secrets or PII.
- **Rule:** Treat errors as structured communication stating what failed, where, and why.

## 7. Optimize for the Diff, Not the Demo
- **Problem:** Monolithic diffs that mix unrelated refactoring, formatting noise, and new behavior make review and rollback hazardous.
- **Solution:** Keep structural refactoring isolated from new feature behavior; deliver cohesive, atomic phases.
- **Rule:** Code is not complete when it merely works locally; it is complete when it is understandable, verifiable, reviewable, and safe to roll back.

---

## Quick Verification Checklist
- [ ] **Guard Clauses:** Early returns/throws replace deep conditional nesting.
- [ ] **Domain Naming:** Identifiers express business intent rather than generic technical types.
- [ ] **Boundaries:** External payloads and DB rows are mapped at explicit Adapter/Repository boundaries.
- [ ] **Strict States:** Explicit `sealed` types/unions prevent nonsensical state combinations.
- [ ] **Pure Decisions:** Business calculations are isolated from I/O and side effects.
- [ ] **Structured Errors:** Typed failures and safe diagnostic context replace generic exceptions.
- [ ] **Atomic Diffs:** Refactoring is strictly separated from behavioral feature changes.