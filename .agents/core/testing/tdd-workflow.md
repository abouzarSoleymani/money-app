# Test-Driven Development (TDD) Workflow

## 1. The Red-Green-Refactor Cycle

```text
    +-----------------------------------------------+
    |                                               |
    v                                               |
[ 1. RED ] ──> Write failing test asserting behavior|
    |                                               |
    v                                               |
[ 2. GREEN ] ─> Write minimal code to pass test     |
    |                                               |
    v                                               |
[ 3. REFACTOR ] > Clean code, keep tests passing ────+
```

### Phase 1: RED (Write the Test First)
* Write a single, focused test that asserts desired system behavior.
* Run the test suite and verify that the test **fails for the expected reason** (not due to syntax or compilation error).

### Phase 2: GREEN (Make it Pass)
* Write the minimal production code necessary to satisfy the test.
* Do not prematurely optimize or implement anticipated future requirements.

### Phase 3: REFACTOR (Make it Right)
* Eliminate duplication, improve naming, extract methods, and enforce SOLID principles.
* Run tests continuously during refactoring to guarantee no regression.

---

## 2. Behavior-Driven Assertion Standards

Name tests using the **Given-When-Then** or **Should-When** convention:
* `should_return_404_when_user_not_found()`
* `given_insufficient_balance_when_withdrawing_then_throw_exception()`

Assert observable behavior and outcomes, never internal private variables or implementation details.
