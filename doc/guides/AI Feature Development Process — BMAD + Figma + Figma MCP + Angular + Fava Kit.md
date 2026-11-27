# AI Feature Development Process
## BMAD + Figma + Figma MCP + Angular + Fava Kit

## 1. هدف

هدف این فرآیند، ایجاد یک مسیر یکپارچه بین:

- تحلیلگر
- Backend
- Designer
- Figma
- Frontend
- AI
- Design System
- Fava Kit

است تا یک Feature بدون اختلاف بین **Analysis، Design و Implementation** توسعه داده شود.

اصل اصلی:

> **Analysis مشخص می‌کند چه چیزی و با چه رفتاری باید ساخته شود.**  
> **Figma مشخص می‌کند UI/UX چگونه باشد.**  
> **Fava Kit مشخص می‌کند UI با چه Componentهایی پیاده شود.**  
> **AI این منابع را به هم متصل، پیاده‌سازی و اعتبارسنجی می‌کند.**

---

# 2. منابع اصلی Feature

هر Feature باید بر اساس چهار منبع اصلی توسعه داده شود:

```text
SPEC.md
Figma
Figma Design System
Fava Kit
```

## 2.1 SPEC.md

خروجی Analyst + BMAD.

شامل:

- Business Rules
- Functional Requirements
- User Flow
- Acceptance Criteria
- Validation Rules
- Loading State
- Error State
- Success State
- Permissions
- Data Requirements
- Feature Behavior

`SPEC.md` نباید مسئول جزئیات ظاهری UI باشد.

مثلاً:

```text
Correct:
- User must select at least one member.
- Name is required.
- User can move to the next step after validation.

Incorrect:
- Button must be blue.
- Button must be 120px wide.
- Form must have 24px spacing.
```

---

# 3. Designer

Designer `SPEC.md` را دریافت می‌کند و Feature را بر اساس **Design System موجود در Figma** طراحی می‌کند.

```text
SPEC.md
   +
Figma Design System
        ↓
     Designer
        ↓
      Figma
```

Designer مسئول:

- Layout
- Component placement
- Spacing
- Typography
- Colors
- Visual states
- UX
- Responsive behavior

است.

Designer نباید برای Componentهای موجود دوباره Component جدید طراحی کند.

مثلاً اگر Design System دارای:

```text
Button
Input
Select
Dialog
Stepper
List
Form
```

است، Feature جدید باید از همین Componentها استفاده کند.

---

# 4. Backend

Backend بر اساس:

```text
SPEC.md
+
Backend Dev Story
```

پیاده‌سازی می‌شود.

Backend به Figma وابسته نیست.

Figma فقط برای UI/UX است.

---

# 5. Design Validation

قبل از Frontend Build، Design باید با Analysis بررسی شود.

```text
SPEC.md
   +
Figma
   ↓
AI Design Review
```

بررسی شود:

- آیا تمام Requirements در Figma وجود دارند؟
- آیا تمام States طراحی شده‌اند؟
- آیا Validationها قابل نمایش هستند؟
- آیا Loading/Error/Success وجود دارند؟
- آیا User Flow با SPEC مطابقت دارد؟
- آیا Design System رعایت شده است؟
- آیا Component جدید بدون دلیل ساخته نشده است؟

اگر مغایرت وجود داشت:

```text
Figma
  ↓
Design Revision
  ↓
AI Design Review
```

تا زمانی که Design تأیید شود.

---

# 6. Frontend

Frontend برای پیاده‌سازی Feature باید سه منبع داشته باشد:

```text
SPEC.md
+
Approved Figma
+
Fava Kit
```

نقش هرکدام:

| منبع | مسئولیت |
|---|---|
| SPEC.md | Behavior / Business Rules |
| Figma | UI / UX / Layout |
| Fava Kit | Angular Components |

---

# 7. Fava Kit

Fava Kit implementation فرانت‌اندی Design System است.

مثلاً:

```text
Figma                  Fava Kit

Button/Primary      →  FavaButton
Input               →  FavaInput
Select              →  FavaSelect
Dialog              →  FavaDialog
Stepper             →  FavaStepper
List                →  FavaList
Form                →  FavaForm
```

Frontend نباید برای Componentهای موجود، Component مشابه بسازد.

مثلاً اگر `FavaDialog` وجود دارد:

```text
Wrong:
CreateCommitteeDialog

Correct:
FavaDialog
+
Feature-specific composition
```

---

# 8. Figma MCP

Figma MCP برای این است که AI بتواند Design واقعی را Inspect کند.

MCP نباید به‌عنوان ابزار تبدیل مستقیم Figma به Code استفاده شود.

هدف:

```text
Figma
   ↓
Figma MCP
   ↓
AI
   ↓
Inspect Design
   ↓
Map Components
   ↓
Angular Implementation
```

AI باید بتواند موارد زیر را از Figma بررسی کند:

- Components
- Component variants
- Layout
- Spacing
- Typography
- Colors
- Position
- Alignment
- States
- Responsive behavior
- Component hierarchy

---

# 9. آیا Frontend Developer باید Figma را ببیند؟

بله.

Figma MCP جای Developer یا Figma را نمی‌گیرد.

مدل صحیح:

```text
Developer
   +
AI
   +
Figma MCP
```

است.

Developer باید Figma را به‌عنوان مرجع UI/UX بررسی کند و AI از MCP برای استخراج دقیق‌تر اطلاعات Design استفاده کند.

هدف MCP کاهش حدس و خطای دستی است، نه حذف بررسی انسانی.

---

# 10. فرآیند Frontend Implementation

Frontend ابتدا باید:

### Step 1 — Read SPEC

Behavior و Business Rules را مشخص کند.

### Step 2 — Inspect Figma

با Figma MCP، Design را بررسی کند.

### Step 3 — Map Components

هر Component موجود در Figma را با Fava Kit تطبیق دهد.

مثلاً:

```text
Figma Stepper
    ↓
FavaStepper

Figma Input
    ↓
FavaInput

Figma List
    ↓
FavaList
```

### Step 4 — Implement

Feature با استفاده از:

```text
SPEC
+
Figma
+
Fava Kit
```

پیاده‌سازی شود.

### Step 5 — Verify

Implementation با Figma و SPEC مقایسه شود.

---

# 11. مثال Feature

فرض کنیم Feature:

```text
Create Committee
```

است.

SPEC:

```text
Steps:
1. Basic Information
2. Members
3. Confirmation

Rules:
- Name is required.
- Type is required.
- At least one member is required.

States:
- Initial
- Loading
- Validation Error
- Server Error
- Success
```

Designer در Figma طراحی می‌کند:

```text
Create Committee

┌─────────────────────────────────────┐
│ ① Basic → ② Members → ③ Confirm    │
│                                     │
│ Name       [________________]       │
│ Type       [________________]       │
│                                     │
│                  [Cancel] [Next]    │
└─────────────────────────────────────┘
```

و از Design System موجود استفاده می‌کند.

---

# 12. Frontend Component Mapping

مثلاً Figma شامل:

```text
Stepper
Form
Input
Select
List
Button
Dialog
```

باشد.

Frontend باید آن‌ها را به Fava Kit Mapping کند:

```text
Figma                 Fava Kit

Stepper            →  FavaStepper
Form               →  FavaForm
Input              →  FavaInput
Select             →  FavaSelect
List               →  FavaList
Button             →  FavaButton
Dialog             →  FavaDialog
```

سپس Feature ساخته می‌شود:

```text
CreateCommitteeComponent
│
├── FavaStepper
│
├── Step 1
│   └── FavaForm
│       ├── FavaInput
│       └── FavaSelect
│
├── Step 2
│   └── FavaList
│
└── Step 3
    └── Summary
```

---

# 13. نمونه Prompt برای Frontend + Figma MCP

وقتی Figma MCP متصل است، Prompt باید مشخص کند که AI از چه منابعی استفاده کند.

```text
Implement this feature based on:

1. SPEC.md as the source of truth for business rules and behavior.
2. The approved Figma design as the source of truth for UI/UX, layout, spacing, and visual details.
3. Fava Kit as the source of truth for Angular UI components.

Use Figma MCP to inspect the approved Figma design.

Before implementation:

- Inspect the Figma frame and identify its component hierarchy.
- Identify layout, spacing, typography, states, and responsive behavior.
- Map Figma components to existing Fava Kit components.
- Reuse existing Fava Kit components whenever an equivalent exists.
- Do not create duplicate UI components.
- Do not invent UI that is not supported by the Figma design or SPEC.
- If Figma and SPEC conflict, stop and report the conflict instead of guessing.

Then implement the feature in Angular using:
- Existing project architecture
- SPEC.md
- Approved Figma design
- Fava Kit

After implementation, verify the result against:

- SPEC behavior
- Acceptance Criteria
- Figma UI/UX
- Design System
- Fava Kit usage
```

---

# 14. نمونه Prompt برای Feature دارای Stepper

```text
Inspect the "Create Committee" frame in Figma using Figma MCP.

Implement this feature in Angular based on SPEC.md.

The feature contains:
- Stepper
- Basic Information Form
- Members List
- Confirmation Step

Use Fava Kit components wherever an equivalent exists:

- Stepper
- Form
- Input
- Select
- List
- Button
- Dialog

First:

1. Read SPEC.md.
2. Inspect the Figma design through Figma MCP.
3. Identify the component hierarchy and layout.
4. Map Figma components to Fava Kit components.
5. Check for any conflict between SPEC and Figma.

If there is a conflict, do not guess. Report it.

Then implement the feature using the existing Angular architecture and Fava Kit.

Do not create duplicate UI components.

After implementation, verify:

- Business rules match SPEC.
- All required states are implemented.
- Layout matches Figma.
- Existing Fava Kit components are used.
- No unnecessary custom UI components were introduced.
```

---

# 15. Final AI Review

بعد از Build، AI باید Implementation را با سه منبع بررسی کند:

```text
SPEC
+
Figma
+
Fava Kit
```

### Functional Review

```text
✓ Acceptance Criteria
✓ Business Rules
✓ Validation
✓ Loading State
✓ Error State
✓ Success State
```

### Visual Review

```text
✓ Layout
✓ Position
✓ Spacing
✓ Typography
✓ Colors
✓ Responsive behavior
```

### Design System Review

```text
✓ Correct Fava Kit components
✓ No duplicate components
✓ No unnecessary custom styling
✓ Correct component variants
✓ Correct Design System usage
```

---

# 16. اصل Source of Truth

هر منبع فقط مسئول حوزه خودش است:

| موضوع | Source of Truth |
|---|---|
| Business Rules | SPEC.md |
| Acceptance Criteria | SPEC.md |
| Backend Behavior | SPEC.md + Backend Story |
| UX | Figma |
| Visual Design | Figma |
| Design Tokens | Design System |
| UI Components | Fava Kit |
| Angular Architecture | Project Architecture |
| Implementation | Angular Code |
| Consistency | AI + Human Review |

در صورت Conflict، Developer نباید حدس بزند.

```text
Conflict
   ↓
Report
   ↓
Resolve
   ↓
Continue
```

---

# 17. اصل مهم

این منابع جای یکدیگر را نمی‌گیرند:

```text
SPEC ≠ Figma
Figma ≠ Fava Kit
Fava Kit ≠ Business Logic
MCP ≠ Figma
MCP ≠ Developer
AI ≠ Designer
```

بلکه:

```text
SPEC
 ↓
WHAT / WHY / BEHAVIOR

Figma
 ↓
HOW IT LOOKS / UX

Fava Kit
 ↓
HOW UI IS IMPLEMENTED

Figma MCP
 ↓
HOW AI INSPECTS THE DESIGN

AI
 ↓
CONNECT + IMPLEMENT + VERIFY

Developer
 ↓
ARCHITECTURE + REVIEW + FINAL DECISION
```

---

# 18. فرآیند کامل Feature

```text
                         REQUIREMENT
                              │
                              ▼
                      ┌───────────────┐
                      │ Analyst + AI  │
                      └───────┬───────┘
                              │
                              ▼
                          SPEC.md
                              │
                 ┌────────────┴────────────┐
                 │                         │
                 ▼                         ▼
          Backend Story                Designer
                 │                         │
                 ▼                         ▼
          Backend Build                 Figma
                                           │
                                  Design System
                                           │
                                           ▼
                                  AI Design Review
                                           │
                              ┌────────────┴────────────┐
                              │                         │
                           Conflict                  Approved
                              │                         │
                              ▼                         ▼
                          Revision             Frontend Dev Story
                                                        │
                                                        ▼
                                              ┌────────────────┐
                                              │ Frontend AI     │
                                              └───────┬────────┘
                                                      │
                            ┌─────────────────────────┼──────────────────┐
                            │                         │                  │
                            ▼                         ▼                  ▼
                         SPEC.md                  Figma            Fava Kit
                            │                    + MCP                 │
                            │                         │                  │
                            └─────────────────────────┼──────────────────┘
                                                      │
                                                      ▼
                                             Angular Implementation
                                                      │
                                                      ▼
                                              AI + Developer Review
                                                      │
                                  ┌───────────────────┼───────────────────┐
                                  │                   │                   │
                                  ▼                   ▼                   ▼
                                SPEC                Figma              Fava Kit
                                  │                   │                   │
                                  └───────────────────┼───────────────────┘
                                                      ▼
                                                     DONE
```

---

# 19. خلاصه فرآیند

```text
Analyst
  ↓
SPEC.md
  ↓
Designer
  ↓
Figma + Design System
  ↓
Design Validation
  ↓
Frontend
  ↓
SPEC + Figma + Figma MCP + Fava Kit
  ↓
Angular Implementation
  ↓
AI + Developer Review
  ↓
DONE
```

## اصل نهایی

> **Analyst می‌گوید Feature چه کاری انجام دهد.**
>
> **Designer می‌گوید Feature چگونه دیده و استفاده شود.**
>
> **Figma مرجع UI/UX است.**
>
> **Fava Kit مرجع Componentهای Angular است.**
>
> **Figma MCP به AI کمک می‌کند Design را دقیق Inspect کند.**
>
> **Frontend، SPEC و Figma را با استفاده از Fava Kit به Angular Code تبدیل می‌کند.**
>
> **AI در پایان بررسی می‌کند که SPEC، Figma و Code با یکدیگر سازگار باشند.**
>
> **Developer تصمیم نهایی معماری و کیفیت را تأیید می‌کند.**