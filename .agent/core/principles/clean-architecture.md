# Universal Clean Architecture Principles

- **Separation of Concerns:** Keep Business Logic (Domain), External Interfaces (Presentation/API), and Data Access (Repository/Data) decoupled.
- **Dependency Inversion:** High-level policy must never depend on low-level detail. Domain layer imports zero external UI/database frameworks.
- **Explicit Contracts:** Define domain models, interfaces, and DTOs with strict boundaries. Never pass raw DB models directly to UI/Clients.

> 📚 **Deep Dive Guide:** For full hexagonal boundaries, domain modeling, and boundary crossing rules, see [`../architecture/software-architecture.md`](../architecture/software-architecture.md).
