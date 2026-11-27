---
description: Production-grade Flutter 3.x & Dart 3.x Architecture Rules
globs: "**/*.dart"
---
# Flutter & Dart 3 Production Rules

- **Version Awareness:** Always inspect `pubspec.yaml` to verify SDK constraints. Utilize Dart 3 features (`sealed` classes for exhaustive state matching, `records`, `patterns`) when SDK >= 3.0.0.
- **Architecture:** Feature-first structure (`lib/src/features/<feature>/{data, domain, presentation}`).
- **Domain Purity:** Domain layer must be pure Dart with zero Flutter framework or UI dependencies to guarantee fast, headless unit testability.
- **State Management:** Riverpod 2.x (with code generation `@riverpod`) or BLoC. Choose based on project existing conventions; never force a rewrite of state management.
- **Rendering & Impeller Optimization:** Mark widgets `const` whenever parameters are compile-time constants. Avoid expensive `saveLayer` calls, redundant opacity layers, or unbounded layout recalculations to ensure 60/120fps fluid rendering on Flutter Impeller.
- **Testing & Verification:** Zero warnings in `dart analyze`. Every user story must be accompanied by widget tests (`testWidgets`) and unit tests before completion.
