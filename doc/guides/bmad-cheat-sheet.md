# BMAD v6 Developer Flow Cheat Sheet

A simple guide for developing features and fixing bugs.

> **Rule:** Use a new chat for each workflow. Do not combine multiple workflows in the same conversation.

---

# Important: bmad-build vs bmad-agent-dev

In BMAD v6, older commands like `bmad-quick-dev` are deprecated. You now have two distinct paths, but one is the official standard:

- **`bmad-build` (Official Standard):** This is the canonical, principled choice for standard daily development. It focuses directly on executing tasks, outputting code, and strictly following the project's architecture (from `project-context.md`) quickly and efficiently. **This should be your default choice for >90% of your work.**
- **`bmad-agent-dev` (Persona / Collaboration):** Use this only when you explicitly want to converse with the "Amelia" Senior Developer persona. Best used when you need deep technical advice, want to brainstorm implementation details in a pair-programming style, or need conversational guidance before coding.

---

# 1. New Task

## Small Task

Examples:
- Add an API
- Update the UI
- Add validation

Run:

`bmad-build`

Flow:

Understand → Plan → Implement → Test → Review

---

## Unclear Task

Examples:
- Improve the notification system
- Add a permission system

First run:

`bmad-spec`

Then run:

`bmad-build`

---

# 2. Bug Fix

## Unknown Cause

Examples:
- Messages fail after reconnect
- Wrong status
- Race condition

First run:

`bmad-deep-recon` (or simply ask the AI to investigate in a normal chat)

Expected output:
- Root cause
- Affected files
- Proposed fix

Then run:

`bmad-build`

Finally run:

`bmad-code-review`

Flow:

Investigate → Fix → Review

---

## Known Cause

Examples:
- Typo
- Wrong condition
- Simple rename

Run directly:

`bmad-build`

---

# 3. Large Feature

Use this workflow when:
- The feature has multiple stories
- The architecture changes
- A new data model is required

Flow:

`bmad-prd`

↓

`bmad-architecture`

↓

`bmad-create-epics-and-stories`

↓

`bmad-build`

↓

`bmad-code-review`

---

# 4. After Code Changes

Ask yourself:

Did the change affect any of these?

- New API
- New route
- New permission
- Data model changes
- Architecture changes
- New dependency

If **Yes**, update:

- `docs/project-context.md`
- `docs/architecture.md`
- `docs/decision-log.md`

If **No**, no documentation update is needed.

---

# 5. Code Review

After implementation, run:

`bmad-code-review`

Review:
- New bugs
- Breaking changes
- Performance
- Security
- Test coverage

---

# 6. Documentation Sync

Only use this after:
- Completing an epic
- A major refactor
- Architecture changes

Run:

`bmad-project-context`

---

# 7. Party Mode

Use for:
- Brainstorming
- Architecture discussions
- Trade-off analysis
- Retrospectives

Do **not** use for:
- Coding
- Regular bug fixes
- Story implementation

---

# Quick Reference

| Situation | Command |
|-----------|---------|
| Not sure where to start | `bmad-help` |
| Small task & Known Bug | `bmad-build` |
| Deep discussion/Pair programming | `bmad-agent-dev` |
| Unclear requirements | `bmad-spec` |
| Unknown bug root-cause analysis | `bmad-deep-recon` |
| Large feature | `bmad-prd` |
| Code review | `bmad-code-review` |
| Full documentation sync | `bmad-project-context` |

---

# Golden Rule

Understand first.

Then design.

Then build.

Flow:

Investigate / Specify

↓

Architecture

↓

Development

↓

Test

↓

Review

↓

Documentation
