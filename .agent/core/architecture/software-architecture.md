# Enterprise Software Architecture & Design Principles

## 1. Clean & Hexagonal Architecture (Ports and Adapters)

Clean Architecture enforces the **Dependency Inversion Principle** at the macro-architectural scale. The fundamental rule is: **Dependencies can only point inward toward high-level policy. High-level policy must never depend on low-level detail.**

```text
                  +-----------------------------------+
                  |      External World / Drivers     |
                  |  (HTTP Controllers, UI, DB, CLI)  |
                  |   +---------------------------+   |
                  |   |    Adapters / Gateways    |   |
                  |   |   +-------------------+   |   |
                  |   |   |   Use Cases / App |   |   |
                  |   |   |   +-----------+   |   |   |
                  |   |   |   |  Domain   |   |   |   |
                  |   |   |   | Entities  |   |   |   |
                  |   |   |   +-----------+   |   |   |
                  |   |   +-------------------+   |   |
                  |   +---------------------------+   |
                  +-----------------------------------+
```

### Layer Responsibilities

1. **Domain Layer (Core):**
   - Contains pure Entities, Value Objects, and Domain Exceptions.
   - **Zero external dependencies:** Must not import database libraries (TypeORM/Prisma), HTTP frameworks, UI libraries (Flutter/React), or ORM annotations.
   - Contains business invariants: Rules that must always hold true regardless of who uses the system.

2. **Application / Use Case Layer:**
   - Coordinates user intents and business workflows.
   - Defines **Input Boundary (Use Case Interface)** and **Output Boundary (Ports/Interfaces)** for persistence, email, external APIs, etc.
   - Orchestrates entities to achieve a concrete business task (e.g., `CreateOrderUseCase`).

3. **Interface Adapters (Gateways / Presenters):**
   - Implements ports declared by the application layer.
   - Converts data from the format most convenient for use cases and entities to the format most convenient for external agencies (database, web, UI).
   - Examples: Repositories, API Controllers, Event Consumers.

4. **Frameworks & Drivers:**
   - Outermost layer containing concrete frameworks, databases, tools, UI widgets, and web servers.
   - All code here is replaceable glue code.

---

## 2. The Dependency Rule & Boundary Crossing

When crossing architectural boundaries, data must always be mapped into **Data Transfer Objects (DTOs)** or domain models.

### Anti-Patterns to Strictly Avoid:
* **Leaking ORM Entities to the UI/API:** Never expose TypeORM/Prisma models or SQL row schemas directly in HTTP responses or UI widgets.
* **Leaking HTTP Requests to the Domain:** Never pass `Express.Request` or `BuildContext` into a Domain Service or Use Case.
* **Circular Dependencies:** Modules must maintain acyclic dependencies. Use event publication or interface extraction to decouple interdependent modules.

---

## 3. Domain-Driven Design (DDD) Tactical Patterns

* **Entity:** An object defined by its identity that runs through time and different representations (e.g., `User(id: "usr_123")`).
* **Value Object:** An immutable object defined entirely by its attributes (e.g., `Money(amount: 100, currency: "USD")`, `EmailAddress("user@domain.com")`). Two value objects with identical attributes are equal.
* **Aggregate Root:** A cluster of associated entities and value objects treated as a single unit for data changes. External references may only hold references to the Aggregate Root.
* **Repository:** An abstraction presenting an in-memory collection interface for storing and retrieving Aggregate Roots.

---

## 4. Architectural Decision Records (ADRs)

Document every significant architectural decision using this format:
1. **Title:** Decision name and status (Proposed / Accepted / Superseded).
2. **Context:** What is the technical or business problem being addressed?
3. **Decision:** What is the chosen solution and architectural pattern?
4. **Consequences:** What are the positive trade-offs, negative trade-offs, and maintenance burdens?
