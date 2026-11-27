# SOLID Principles & Enterprise Design Patterns

## 1. SOLID Principles in Practice

### S — Single Responsibility Principle (SRP)
* **Definition:** A class or module should have one, and only one, reason to change (meaning: it is responsible to one, and only one, actor/stakeholder).
* **Smell:** A class that handles user business logic, sends email notifications, and queries the database.
* **Refactoring:** Split into `UserService` (business rules), `NotificationService` (email delivery), and `UserRepository` (persistence).

### O — Open/Closed Principle (OCP)
* **Definition:** Software entities should be open for extension, but closed for modification.
* **Smell:** Long `switch/case` or chained `if/else` statements that must be updated whenever a new type or provider is introduced.
* **Refactoring:** Use the **Strategy Pattern** or polymorphism. Define an interface and implement new classes for new behavior without modifying existing tested code.

### L — Liskov Substitution Principle (LSP)
* **Definition:** Subtypes must be substitutable for their base types without altering the correctness of the program.
* **Smell:** Subclasses overriding a parent method to throw `NotImplementedException` or returning unexpected nulls.
* **Rule:** Preconditions cannot be strengthened in a subtype; postconditions cannot be weakened.

### I — Interface Segregation Principle (ISP)
* **Definition:** Clients should not be forced to depend on interfaces they do not use.
* **Smell:** "Fat" interfaces with dozens of methods where implementing classes leave half of them empty.
* **Refactoring:** Break large interfaces into focused, role-based interfaces (e.g., `ReadableRepository` and `WritableRepository`).

### D — Dependency Inversion Principle (DIP)
* **Definition:** High-level modules should not import anything from low-level modules. Both should depend on abstractions (interfaces). Abstractions should not depend on details; details should depend on abstractions.

---

## 2. Essential Production Design Patterns

| Pattern | Category | Intent | Production Use Case |
|---|---|---|---|
| **Strategy** | Behavioral | Define a family of interchangeable algorithms | Payment gateways (Stripe, PayPal), Authentication strategies (JWT, OAuth) |
| **Adapter** | Structural | Convert the interface of a class into another interface clients expect | Wrapping a third-party SDK to match an internal domain Port |
| **Factory / Factory Method** | Creational | Decouple object creation from business logic | Instantiating complex entities or notification dispatchers |
| **Repository** | Architectural | Mediate between domain and data mapping layers | In-memory collection abstraction over SQL/NoSQL databases |
| **Observer / PubSub** | Behavioral | Notify multiple dependent objects upon state changes | Event-driven architecture, domain events, UI state subscriptions |
| **Decorator** | Structural | Attach additional responsibilities dynamically | Logging, caching, authorization wrappers around services |
