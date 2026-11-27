# Clean Code, Maintainability & Senior Coding Standards

## 1. Intent-Revealing Naming Standards

* **Variables & Properties:** Describe what data is held. Use nouns: `orderTotal`, `currentUser`, `isPaymentVerified`.
* **Functions & Methods:** Describe the action performed. Use active verbs: `calculateTax()`, `dispatchNotification()`, `findUserById()`.
* **Booleans:** Prefix with `is`, `has`, `can`, or `should`: `isValid`, `hasPermission`, `canRefund`.
* **Avoid Disinformation:** Never include the implementation type in the variable name unless language idiomatic: avoid `userList` (prefer `users`), `orderDict` (prefer `ordersByCustomerId`).

---

## 2. Function & Method Design

1. **Do One Thing:** A function should perform a single conceptual task and perform it completely.
2. **Small Scope & Low Complexity:** Functions should fit on a single screen (ideally 10-25 lines). Keep Cyclomatic Complexity $\le 10$.
3. **Guard Clauses over Deep Nesting:**
   ```typescript
   // BAD: Deep nesting
   function processOrder(order: Order) {
     if (order != null) {
       if (order.isPaid) {
         if (order.items.length > 0) {
           ship(order);
         }
       }
     }
   }

   // GOOD: Clean Guard Clauses
   function processOrder(order: Order) {
     if (!order) throw new InvalidOrderException("Order is required");
     if (!order.isPaid) throw new PaymentRequiredException("Order not paid");
     if (order.items.length === 0) throw new EmptyOrderException("No items");

     ship(order);
   }
   ```
4. **Command-Query Separation (CQS):**
   * **Commands:** Mutate state, return void (or mutation status/ID).
   * **Queries:** Return data, cause zero observable side effects.

---

## 3. Immutability & Side-Effect Management

* Prefer `const` / `final` / `readonly` bindings by default.
* Never mutate incoming function parameters. Return new instances or transformed copies.
* Confine side effects (I/O, database writes, network calls, state mutations) to the perimeter of your architecture. Pure business logic should remain side-effect free.
