# Enterprise Testing Strategy & The Testing Pyramid

## 1. The Production Testing Pyramid

```text
                     / \
                    /   \
                   / E2E \         ~10% (Critical User Flows)
                  /-------\
                 / Integr- \       ~20% (Adapters, DB, External APIs)
                /   ation   \
               /-------------\
              /  Component /  \    ~20% (UI Widgets, Interactive Elements)
             /     Widget      \
            /-------------------\
           /      Unit Tests     \ ~50% (Domain Logic, Use Cases, Utils)
          /-----------------------\
```

---

## 2. Test Category Specifications

### A. Unit Testing
* **Target:** Domain Entities, Value Objects, Use Cases, Helper Functions.
* **Execution Speed:** Fast (under 2ms per test). In-memory execution with zero external I/O.
* **Isolation:** Mock/stub external interfaces (Ports). Never connect to real databases or networks.

### B. Integration Testing
* **Target:** Repository implementations, database adapters, HTTP endpoints, cache layers.
* **Isolation:** Run against real containerized dependencies (e.g., Testcontainers for PostgreSQL/Redis).
* **Focus:** Verify schema mapping, query generation, foreign key constraints, and adapter compliance.

### C. Component & Widget Testing
* **Target:** Frontend components (React, Next.js) and Flutter widgets.
* **Focus:** Component rendering, state transitions, user event handlers (clicks, typing), accessibility assertions.

### D. End-to-End (E2E) Testing
* **Target:** Core business flows (e.g., Registration $\to$ Checkout $\to$ Order Confirmation).
* **Tools:** Playwright, Flutter Integration Test.
* **Rule:** Reserve E2E tests for happy paths and critical failure paths; avoid testing every minor permutation in E2E.

---

## 3. Eliminating Flaky Tests

1. **Zero Real Clocks:** Always inject a clock abstraction or use fake timers (`vi.useFakeTimers()`, `tester.pump()`).
2. **Clean State per Test:** Each test must start with a clean database/state. Never share mutable state between tests.
3. **Avoid Arbitrary Sleeps:** Never use `sleep(1000)`. Always wait for explicit conditions, element visibility, or promise resolution.
