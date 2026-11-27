# Senior Code Review Guide & Verification Checklist

## 1. Code Review Mindset

Code review is a critical engineering quality gate designed to protect system stability, security, maintainability, and team velocity.

* **Primary Goal:** Verify correctness, architecture, security, performance, and test coverage.
* **Secondary Goal:** Foster knowledge sharing and maintain cohesive patterns across the codebase.

---

## 2. Structured Senior Review Checklist

### A. Architectural & Design Integrity
- [ ] Does this change respect the project architectural boundaries (Clean/Hexagonal/Modular)?
- [ ] Are domain entities kept free of framework/ORM/UI dependencies?
- [ ] Are dependencies injected via interfaces rather than instantiated concretely?
- [ ] Is there any violation of SRP, OCP, or DIP?

### B. Correctness & Edge Cases
- [ ] Are null, undefined, and empty states handled gracefully?
- [ ] Are boundary values (min, max, off-by-one errors) thoroughly verified?
- [ ] Is error handling exhaustive? Are async promises/futures properly caught?
- [ ] Are concurrent mutations protected against race conditions?

### C. Security & Data Protection
- [ ] Are all inputs validated at the boundary (DTOs, schemas, types)?
- [ ] Are database queries parameterized to prevent SQL injection?
- [ ] Are authorization guards applied to verify object-level ownership?
- [ ] Are secrets, tokens, or PII prevented from being logged or exposed?

### D. Performance & Resource Management
- [ ] Are there any N+1 query patterns or missing database indexes?
- [ ] Are streams, database connections, and event listeners properly closed/disposed?
- [ ] Are unnecessary re-renders or allocations eliminated in hot paths?

### E. Automated Test Coverage
- [ ] Does the PR include automated tests verifying the exact acceptance criteria?
- [ ] Do tests assert behavior rather than implementation details?
- [ ] Are edge cases and failure modes explicitly tested?

---

## 3. Feedback Tiers

Label all review comments clearly:
* **[BLOCKER] / [MUST]:** Critical flaw, security vulnerability, data loss risk, or broken contract. Must be resolved before merging.
* **[SHOULD]:** Strong architectural or performance recommendation. Requires justification if skipped.
* **[NIT]:** Minor stylistic, naming, or cosmetic suggestion. Non-blocking.
