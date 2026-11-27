# Operating Guidelines for AI Agents Operating on this Intelligence Package

1. **Framework Agnostic:** The specifications in `docs/reconstruction/` provide pure functional, UI, and data contracts. Do not lock down to a single framework unless requested by the user.
2. **Local-First Purity:** All reconstructed business logic must preserve the zero-knowledge offline privacy guarantee using local storage (IndexedDB / SQLite / Room / CoreData).
3. **Evidence-Driven:** Any claim or implementation detail must trace back to the verified screenshots in `artifacts/screenshots/` and relational records in `data/exploration.db`.
4. **Persian / RTL First:** RTL layout and Jalali date conversions are first-class architectural constraints.
