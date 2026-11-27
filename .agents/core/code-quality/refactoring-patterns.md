# Safe Refactoring Patterns & Technical Debt Elimination

## 1. Principles of Safe Refactoring

* **Definition:** Improving internal code structure without changing external observable behavior.
* **Golden Rule:** **Never refactor without an automated test safety net.** Tests must be green before refactoring, and green after every micro-transformation.
* **Separate Refactoring from Feature Work:** Never combine structural refactoring with new business feature implementation in the same PR.

---

## 2. Essential Refactoring Catalog

### 1. Extract Method / Function
* **When:** A function is too long, handles multiple concerns, or contains repeated logic.
* **Action:** Group cohesive statements into an independent, well-named function.

### 2. Replace Conditional with Polymorphism (Strategy)
* **When:** A conditional statement checks object type or status to perform different operations.
* **Action:** Define an interface and extract each branch into a concrete strategy implementation.

### 3. Introduce Parameter Object
* **When:** A method accepts more than 3 parameters that frequently travel together.
* **Action:** Group parameters into a strongly-typed DTO or Value Object.

### 4. Replace Primitive with Domain Primitive (Value Object)
* **When:** Raw strings or numbers are used for domain concepts with invariants (e.g., `email: string`, `taxRate: number`).
* **Action:** Encapsulate validation and behavior inside an immutable Value Object class.

### 5. Invert Conditional & Guard Clauses
* **When:** Code is buried inside multiple levels of nested `if` statements.
* **Action:** Check error/exit conditions first, return early, and keep happy-path code unindented.
