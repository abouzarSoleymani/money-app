# Spec-Driven Development با AI
## راهنمای عملی GitHub Spec Kit، Spec، Plan، Tasks، Implement و `to-spec`

---

## 1. مقدمه

با ورود Coding Agentهایی مثل Claude Code، Codex، GitHub Copilot، Cursor و سایر Agentها، سرعت تولید کد به‌شدت افزایش پیدا کرده است.

اما یک مشکل جدید به وجود آمده:

> **هرچه Agent در تولید کد سریع‌تر می‌شود، اگر تصمیم‌ها و معماری به‌درستی تعریف نشده باشند، سرعت تولید کد بد هم بیشتر می‌شود.**

Agent می‌تواند در چند دقیقه:

- فایل ایجاد کند
- معماری انتخاب کند
- دیتابیس طراحی کند
- API بسازد
- UI تولید کند
- تست بنویسد
- dependency اضافه کند
- کد موجود را تغییر دهد

اما مشکل اصلی این است که Agent معمولاً **چیزی را که شما نگفته‌اید، خودش فرض می‌کند.**

مثلاً اگر بگوییم:

> یک سیستم Bookmark بساز که کاربر بتواند لینک ذخیره کند.

Agent باید درباره ده‌ها موضوع تصمیم بگیرد:

- آیا Authentication داریم؟
- چند User داریم؟
- Bookmark متعلق به چه کسی است؟
- اگر URL تکراری باشد چه کنیم؟
- Tagها چگونه ذخیره شوند؟
- آیا Tagها چندتایی هستند؟
- API چه ساختاری دارد؟
- Validation چگونه است؟
- Error Handling چگونه است؟
- Logging داریم؟
- دیتابیس چه ساختاری دارد؟
- Telegram Bot چگونه User را شناسایی می‌کند؟
- آیا سرویس Public است؟
- چه کسی اجازه دسترسی دارد؟
- Duplicate چه رفتاری دارد؟
- تست‌ها چگونه نوشته شوند؟

اگر این تصمیم‌ها از قبل مشخص نشده باشند، Agent مجبور است **حدس بزند**.

اینجاست که مفهوم:

# Spec-Driven Development

اهمیت پیدا می‌کند.

---

# 2. Spec-Driven Development چیست؟

Spec-Driven Development یا SDD روشی است که در آن:

> **قبل از اینکه Agent شروع به نوشتن کد کند، Intent، رفتار مورد انتظار، محدودیت‌ها و تصمیم‌های مهم به یک Artifact قابل بررسی تبدیل می‌شوند.**

در روش سنتی AI Coding معمولاً:

```text
Prompt
  ↓
AI Agent
  ↓
Code
  ↓
Test
  ↓
Bug
  ↓
Prompt Again
  ↓
Code Again
```

مشکل این مدل این است که بخش زیادی از تصمیم‌ها داخل Conversation گم می‌شوند.

مدل Spec-Driven:

```text
Intent
   ↓
Specification
   ↓
Clarification
   ↓
Technical Plan
   ↓
Tasks
   ↓
Implementation
   ↓
Verification / Convergence
```

یعنی:

```text
WHAT
 ↓
WHY
 ↓
AMBIGUITIES
 ↓
HOW
 ↓
WORK
 ↓
CODE
 ↓
VERIFY
```

---

# 3. مشکل اصلی Prompt-Driven Development

فرض کنید به Agent بگوییم:

```text
Build a bookmark application.

Use TypeScript and SQLite.
Users should be able to save URLs.
There should be a Telegram bot.
```

این Prompt به ظاهر ساده است.

اما در واقع Gap زیادی دارد.

Agent باید خودش تصمیم بگیرد:

```text
Authentication?
User model?
Ownership?
Duplicate URLs?
Tag structure?
Validation?
API structure?
Telegram identity?
Error handling?
Logging?
Database schema?
Deployment?
Security?
Testing?
```

هر تصمیمی که Agent خودش بگیرد، تبدیل به یک **Assumption** می‌شود.

و Assumptionهای اشتباه معمولاً دیر کشف می‌شوند.

---

# 4. مشکل فقط ناقص بودن Prompt نیست

حتی اگر Prompt بسیار خوب نوشته شود، باز هم احتمال دارد Requirement Gap وجود داشته باشد.

حتی یک BRD یا Business Requirement Document بسیار کامل نیز ممکن است درباره بعضی موارد صحبت نکرده باشد.

بنابراین مسئله فقط:

> "Prompt را بهتر بنویس"

نیست.

مسئله این است که:

> **تصمیم‌های مهم باید قبل از Implementation قابل مشاهده، قابل Review و قابل اصلاح باشند.**

---

# 5. اصل طلایی

یکی از مهم‌ترین اصول این روش:

> **هر تصمیمی که قبل از کدنویسی گرفته شود، ارزان‌تر از تصمیمی است که بعد از کدنویسی اصلاح شود.**

مثلاً:

```text
تصمیم اشتباه در Spec
        ↓
اصلاح Spec
        ↓
هزینه کم
```

اما:

```text
تصمیم اشتباه
   ↓
Plan اشتباه
   ↓
20 Task
   ↓
100 فایل کد
   ↓
Integration
   ↓
Bug
   ↓
Refactor
   ↓
Regression
```

هزینه چند برابر می‌شود.

---

# 6. GitHub Spec Kit چیست؟

GitHub Spec Kit یک Toolkit برای اجرای Spec-Driven Development با Coding Agentهاست.

هدف آن این است که Agent را از:

```text
Prompt → Code
```

به چیزی شبیه:

```text
Intent
→ Spec
→ Plan
→ Tasks
→ Implement
→ Verify
```

هدایت کند.

Spec Kit یک فرآیند آماده دارد اما قابل Extension و سفارشی‌سازی نیز هست.

مستندات رسمی:

https://github.com/github/spec-kit

مستندات:

https://github.github.com/spec-kit/

Spec Kit رسماً خودش را یک harness برای هدایت Coding Agent در فرآیند توسعه معرفی می‌کند و فقط محدود به یک Agent خاص نیست.

---

# 7. فلسفه اصلی Spec Kit

ایده اصلی بسیار ساده است:

> **قبل از Build کردن، مشخص کن دقیقاً چه چیزی باید Build شود.**

به جای اینکه Agent بگوید:

> "من فکر می‌کنم منظور شما این است..."

می‌خواهیم فرآیند به شکلی باشد که:

```text
User Intent
    ↓
Spec
    ↓
Human Review
    ↓
Plan
    ↓
Human Review
    ↓
Tasks
    ↓
Implementation
```

---

# 8. Constitution چیست؟

در یک پروژه واقعی، فقط Feature مهم نیست.

هر پروژه یک سری قوانین دائمی دارد.

مثلاً:

```text
Architecture
Validation
Logging
Error Handling
Security
Data Flow
Naming
Testing
Dependencies
Database rules
API conventions
```

این‌ها نباید برای هر Feature دوباره از صفر توضیح داده شوند.

برای همین Spec Kit مفهوم:

# Constitution

را دارد.

Constitution را می‌توان به‌عنوان:

> **قانون اساسی پروژه**

در نظر گرفت.

---

# 9. Constitution چه چیزی را نگه می‌دارد؟

مثلاً:

```text
Architecture:
Component → Hook → Store → Service → Repository

Validation:
All external input must be validated.

Logging:
Production code must use structured logging.

Error Handling:
Errors must be normalized at the service boundary.

Database:
Repository layer is the only layer allowed to access persistence.

Security:
Sensitive data must never be logged.
```

این قوانین برای Feature خاص نیستند.

قوانین کل پروژه هستند.

---

# 10. تفاوت Constitution و Spec

این تفاوت بسیار مهم است.

## Constitution

می‌گوید:

> پروژه چگونه باید ساخته شود؟

مثلاً:

```text
We use repository pattern.
We validate external inputs.
We don't allow services to import stores.
```

## Spec

می‌گوید:

> این Feature دقیقاً چه رفتاری باید داشته باشد؟

مثلاً:

```text
User can add a bookmark.
User can assign multiple tags.
Duplicate URL replaces title and tags.
```

بنابراین:

```text
Constitution = Project-wide rules

Spec = Feature-specific intent
```

---

# 11. جریان کامل فعلی Spec Kit

در مستندات فعلی Spec Kit، مسیر کامل برای یک Feature تولیدی تقریباً این است:

```text
Constitution
      ↓
Specify
      ↓
Clarify
      ↓
Plan
      ↓
Checklist / Analyze
      ↓
Tasks
      ↓
Implement
      ↓
Converge
```

مسیر رسمی فعلی شامل `converge` نیز هست که Implementation را در برابر Spec، Plan و Tasks بررسی می‌کند.

برای Featureهای کوچک‌تر می‌توان مسیر کوتاه‌تر را استفاده کرد:

```text
Specify
 ↓
Plan
 ↓
Tasks
 ↓
Implement
 ↓
Converge
```

---

# 12. مرحله 1 — Constitution

این مرحله معمولاً یک بار برای پروژه انجام می‌شود.

هدف:

```text
Define project-wide principles.
```

مثلاً:

```text
- TypeScript
- Repository pattern
- Structured logging
- Input validation
- Centralized error handling
- Database access rules
- API conventions
- Testing conventions
```

بعد از آن Agent هنگام Feature Development این قوانین را در نظر می‌گیرد.

---

# 13. مرحله 2 — Specify

در این مرحله می‌گوییم:

> چه چیزی می‌خواهیم بسازیم؟

نکته مهم:

## Specify نباید تبدیل به Technical Plan شود.

در این مرحله تمرکز روی:

```text
WHAT
WHY
BEHAVIOR
ACCEPTANCE
```

است.

نه:

```text
Which class?
Which repository?
Which file?
Which library?
Which function?
```

---

# 14. User Story

Spec معمولاً Feature را به User Story تبدیل می‌کند.

مثلاً:

```text
As a user,
I want to save a bookmark,
so that I can access it later.
```

اما User Story به تنهایی کافی نیست.

باید Acceptance Criteria هم داشته باشیم.

---

# 15. Acceptance Criteria

مثلاً:

```text
Given the user provides a valid URL
When the bookmark is submitted
Then the bookmark is stored.
```

یا:

```text
Given the URL already exists
When the user submits it again
Then the existing bookmark is updated.
```

Acceptance Criteria باعث می‌شود:

> "موفقیت" قابل تعریف باشد.

---

# 16. چرا Acceptance Criteria مهم است؟

بدون آن:

```text
User:
"Bookmark بساز."

Agent:
"ساختم."
```

با آن:

```text
User:
"Bookmark بساز."

Spec:

- URL required
- title required
- tags optional
- duplicate behavior defined
- Telegram flow defined
- authentication defined
- ownership defined

Agent:
"دقیقاً این رفتار را پیاده می‌کنم."
```

---

# 17. مرحله 3 — Clarify

یکی از ارزشمندترین بخش‌های فرآیند همین مرحله است.

Clarify برای پیدا کردن:

```text
Unknowns
Ambiguities
Gaps
Conflicting assumptions
```

است.

Agent عملاً می‌پرسد:

> "در مورد این موضوع تصمیم نگرفته‌ایم. تصمیم شما چیست؟"

---

# 18. مثال Clarify

فرض کنید Spec گفته:

```text
User can save bookmarks.
```

Agent می‌پرسد:

```text
How is the user identified?
```

گزینه‌ها:

```text
A. Authentication system
B. Telegram account ID
C. Single-user application
D. API token
E. Other
```

شما انتخاب می‌کنید.

این تصمیم وارد Spec می‌شود.

---

# 19. چرا Clarify از Prompt بهتر است؟

در Prompt معمولی:

```text
Agent sees missing information
        ↓
Agent guesses
```

در Spec-Driven:

```text
Agent sees missing information
        ↓
Agent asks
        ↓
Human decides
        ↓
Decision becomes part of Spec
```

این تفاوت بسیار مهم است.

---

# 20. Clarify باید قبل از Plan انجام شود

ترتیب منطقی:

```text
Specify
   ↓
Find unknowns
   ↓
Clarify
   ↓
Freeze intent
   ↓
Plan
```

اگر قبل از حل Ambiguity وارد Plan شویم:

```text
Ambiguous Requirement
       ↓
Wrong Technical Plan
       ↓
Wrong Tasks
       ↓
Wrong Code
```

---

# 21. مرحله 4 — Plan

اینجا سؤال عوض می‌شود.

تا اینجا پرسیدیم:

> چه می‌خواهیم؟

حالا می‌پرسیم:

> چگونه آن را در این Codebase بسازیم؟

Plan باید بین سه چیز ارتباط برقرار کند:

```text
Constitution
     +
Spec
     +
Existing Codebase
     ↓
Technical Plan
```

---

# 22. Plan باید چه چیزهایی را مشخص کند؟

مثلاً:

```text
Architecture
Project structure
Data model
API contracts
Dependencies
Interfaces
Data flow
Validation
Error handling
Testing strategy
Integration points
Migration strategy
```

---

# 23. Plan نباید از Codebase جدا باشد

این یکی از مهم‌ترین نکات برای پروژه‌های Existing است.

Agent نباید فقط Spec را بخواند.

باید:

```text
Spec
+
Constitution
+
Existing architecture
+
Existing code
+
ADRs
```

را ببیند.

چون Feature جدید باید داخل معماری موجود قرار بگیرد.

نه اینکه یک معماری جدید کنار آن بسازد.

---

# 24. مشکل مهم AI در پروژه‌های Existing

یکی از خطرناک‌ترین حالت‌ها:

```text
Existing Architecture
        ↓
Agent doesn't understand it
        ↓
Creates new pattern
        ↓
Duplicates existing abstraction
        ↓
Architecture fragmentation
```

مثلاً:

```text
Existing Repository
Existing Service
Existing Store
Existing Validation
```

وجود دارد.

اما Agent چون آن‌ها را پیدا نکرده، دوباره می‌سازد:

```text
NewRepository
NewService
NewValidator
```

نتیجه:

```text
Architecture Drift
```

---

# 25. Constitution جلوی بخشی از این مشکل را می‌گیرد

اما Constitution به تنهایی کافی نیست.

Agent باید Codebase را هم بررسی کند.

پس:

```text
Constitution
= Rules

Codebase
= Reality

Spec
= Intent

Plan
= Integration of all three
```

---

# 26. مرحله 5 — Tasks

بعد از Plan، Plan به کارهای کوچک تبدیل می‌شود.

مثلاً:

```text
T001 Create database migration
T002 Create bookmark model
T003 Create repository
T004 Create validation
T005 Create API endpoint
T006 Create Telegram handler
T007 Add duplicate handling
T008 Add tests
```

---

# 27. چرا Task Breakdown مهم است؟

چون Agent در یک Task بزرگ ممکن است بخشی از Requirement را فراموش کند.

مثلاً:

```text
"Build the entire bookmark system."
```

خیلی بزرگ است.

ولی:

```text
[ ] Create migration
[ ] Create repository
[ ] Add validation
[ ] Add API
[ ] Add Telegram integration
[ ] Handle duplicates
[ ] Add tests
```

قابل کنترل است.

---

# 28. Taskها باید قابل Verification باشند

Task خوب:

```text
Create repository method for finding bookmark by URL.
```

Task ضعیف:

```text
Improve bookmark handling.
```

Task باید:

- مشخص
- قابل انجام
- قابل بررسی
- قابل تیک‌زدن

باشد.

---

# 29. مرحله 6 — Implement

حالا Agent اجازه دارد کد بزند.

اما تفاوت بزرگ این است که دیگر:

```text
Prompt → Code
```

نداریم.

بلکه:

```text
Constitution
+
Spec
+
Plan
+
Tasks
+
Codebase
        ↓
Implementation
```

داریم.

---

# 30. Implementation در این مدل یعنی اجرای تصمیم‌های قبلی

Agent نباید در این مرحله دوباره طراحی اصلی را از خودش شروع کند.

تصمیم‌ها قبلاً گرفته شده‌اند.

پس:

```text
Specify = Decide WHAT

Clarify = Remove UNKNOWN

Plan = Decide HOW

Tasks = Define WORK

Implement = EXECUTE
```

---

# 31. مرحله 7 — Converge

این قسمت در نسخه فعلی Spec Kit اهمیت زیادی دارد.

هدف:

> بررسی اینکه Implementation واقعاً با Spec، Plan و Tasks هم‌راستا است یا نه.

مثلاً:

```text
Spec:
Telegram must identify the user.

Code:
Telegram handler does not persist ownerId.

Converge:
Gap detected.
```

در این حالت فرآیند تمام نشده است.

Task جدید می‌تواند اضافه شود و Implementation دوباره اجرا شود.

جریان:

```text
Implement
   ↓
Converge
   ↓
Gap?
 ┌─┴─┐
No  Yes
↓    ↓
Done Add tasks
      ↓
   Implement
      ↓
   Converge
```

مستندات رسمی فعلی نیز همین Loop را پیشنهاد می‌کنند تا زمانی که Converged گزارش شود.

---

# 32. Spec به عنوان حافظه پروژه

یکی از ارزشمندترین مزایای این روش:

> Spec فقط برای قبل از Implementation نیست.

بعداً وقتی Feature را تغییر می‌دهیم، Agent می‌تواند بفهمد:

```text
Why was this created?
What behavior was intended?
What decisions were made?
What assumptions were rejected?
What constraints exist?
```

این موضوع برای پروژه‌های Long-Lived بسیار مهم است.

---

# 33. Code به تنهایی Intent را نشان نمی‌دهد

مثلاً کد ممکن است بگوید:

```ts
if (existingBookmark) {
   update(existingBookmark)
}
```

اما کد نمی‌گوید:

> چرا باید Update شود؟

ممکن است دلیل Business این باشد:

> URL باید Unique باشد و Submit مجدد باید Metadata قبلی را Replace کند.

این Intent بهتر است در Spec باقی بماند.

---

# 34. Spec به عنوان Context دائمی

بنابراین:

```text
Code
= How the system currently works

Spec
= Why the feature should behave this way

Constitution
= Rules the system must follow

ADR
= Why important architectural decisions were made
```

این چهار مورد در کنار هم Context بسیار قدرتمندی برای Agent ایجاد می‌کنند.

---

# 35. مدل ذهنی پیشنهادی

برای پروژه‌های جدی می‌توان این مدل را در نظر گرفت:

```text
                 ┌─────────────────┐
                 │  CONSTITUTION   │
                 │ Project Rules   │
                 └────────┬────────┘
                          │
                          ▼
┌───────────┐      ┌─────────────┐
│ User Need │ ───► │    SPEC     │
└───────────┘      └──────┬──────┘
                          │
                          ▼
                    ┌───────────┐
                    │ CLARIFY   │
                    └─────┬─────┘
                          │
                          ▼
                    ┌───────────┐
                    │   PLAN    │
                    └─────┬─────┘
                          │
                          ▼
                    ┌───────────┐
                    │   TASKS   │
                    └─────┬─────┘
                          │
                          ▼
                    ┌───────────┐
                    │IMPLEMENT  │
                    └─────┬─────┘
                          │
                          ▼
                    ┌───────────┐
                    │ CONVERGE  │
                    └─────┬─────┘
                          │
                    ┌─────┴─────┐
                    │           │
                  Gap         Complete
                    │           │
                    ▼           ▼
                 Tasks         Done
```

---

# 36. یک Feature واقعی چگونه اجرا می‌شود؟

فرض کنید Feature:

> اضافه کردن Bookmark از Telegram

است.

## مرحله 1 — Specify

```text
User can send a URL through Telegram.
The system creates a bookmark.
The bookmark belongs to the Telegram account.
```

---

## مرحله 2 — Clarify

Agent سؤال می‌پرسد:

```text
How do we identify the user?
```

Answer:

```text
Telegram account ID.
```

سؤال بعدی:

```text
What happens if URL already exists?
```

Answer:

```text
Replace title and tags.
```

سؤال بعدی:

```text
How does the bot collect data?
```

Answer:

```text
Ask title → URL → tags.
```

حالا Spec کامل‌تر است.

---

# 37. Plan

Agent Codebase را بررسی می‌کند و می‌فهمد:

```text
Telegram Adapter
API Layer
Bookmark Service
Bookmark Repository
SQLite
Validation
Logging
```

و Plan می‌دهد:

```text
Telegram
   ↓
Telegram Adapter
   ↓
Bookmark Service
   ↓
Validation
   ↓
Repository
   ↓
SQLite
```

---

# 38. Tasks

مثلاً:

```text
[ ] Add Telegram interaction state
[ ] Add account ID extraction
[ ] Add title prompt
[ ] Add URL prompt
[ ] Add tags prompt
[ ] Validate URL
[ ] Find existing bookmark
[ ] Replace metadata when duplicate
[ ] Persist bookmark
[ ] Add logging
[ ] Add tests
```

---

# 39. Implement

Agent یکی‌یکی Taskها را اجرا می‌کند.

---

# 40. Converge

Agent بررسی می‌کند:

```text
Does Telegram identify user?
Does duplicate behavior match Spec?
Are tags persisted?
Does validation exist?
Does logging follow Constitution?
```

اگر چیزی missing باشد:

```text
Add task
→ Implement
→ Converge
```

---

# 41. تفاوت Spec Kit با یک Prompt معمولی

| Prompt-Based | Spec-Driven |
|---|---|
| Prompt | Spec |
| Agent guesses | Agent clarifies |
| Code first | Decision first |
| Assumptions hidden | Decisions visible |
| Hard to review | Easy to review |
| Context often lost | Artifacts persist |
| Large change | Small tasks |
| Debug after implementation | Resolve ambiguity before implementation |
| Architecture may drift | Constitution constrains architecture |
| Manual verification | Structured convergence |

---

# 42. نکته مهم: Spec Kit جای برنامه‌نویس نیست

یکی از برداشت‌های اشتباه:

> "پس دیگر برنامه‌نویس لازم نیست."

نه.

Spec Kit باعث نمی‌شود Software Engineering حذف شود.

بلکه ارزش کار مهندسی را به بخش‌های مهم‌تر منتقل می‌کند:

```text
Understanding requirements
Architecture
Data modeling
Trade-offs
Boundaries
Security
Testing strategy
Review
Validation
```

Agent می‌تواند کد بیشتری تولید کند.

اما:

> **تصمیم مهندسی همچنان باید کنترل شود.**

---

# 43. مخصوصاً Data Model

یکی از مهم‌ترین نکات مهندسی در چنین پروژه‌هایی:

> Data Model را نباید بی‌فکر به Agent واگذار کرد.

چون اگر Data Model اشتباه باشد، مشکلات بعدی روی آن ساخته می‌شوند.

```text
Bad Data Model
      ↓
Bad API
      ↓
Bad Service
      ↓
Bad UI
      ↓
Expensive Refactor
```

ولی:

```text
Good Data Model
      ↓
Cleaner Repository
      ↓
Cleaner Services
      ↓
Cleaner API
```

بنابراین برای پروژه‌های جدی:

> Data Model، ownership، relationships، constraints و invariants باید با دقت انسانی Review شوند.

---

# 44. Spec و Data Model

Spec باید Business behavior را تعریف کند.

Plan باید آن را به Data Model تبدیل کند.

مثلاً:

```text
Spec:

A bookmark belongs to one user.
A bookmark can have multiple tags.
A URL is unique per user.
```

Plan می‌تواند نتیجه بگیرد:

```text
users
bookmarks
tags
bookmark_tags
```

و:

```text
UNIQUE(user_id, normalized_url)
```

این تبدیل:

```text
Business Rule
→ Data Constraint
```

یکی از مهم‌ترین کارهای Technical Planning است.

---

# 45. Existing Project

Spec-Driven Development فقط برای پروژه جدید نیست.

در پروژه Existing حتی مهم‌تر است.

چون Agent باید با:

```text
Existing Architecture
Existing Patterns
Existing Dependencies
Existing Data
Existing APIs
Existing Conventions
Existing ADRs
```

هماهنگ شود.

---

# 46. Rule مهم برای Brownfield

در پروژه Existing:

> **اول Codebase را بفهم، بعد Spec را به معماری موجود وصل کن.**

نه:

```text
Spec
 ↓
New Architecture
 ↓
Ignore Existing Code
```

بلکه:

```text
Spec
+
Existing Architecture
+
Constitution
+
ADRs
 ↓
Compatible Plan
```

---

# 47. Spec Kit برای Bug Fix هم قابل استفاده است

Spec Kit فقط برای Feature نیست.

نسخه فعلی ابزار Extension مربوط به Bug Fix هم دارد.

فرآیند:

```text
Bug Report
   ↓
Assess
   ↓
Root Cause
   ↓
Fix
   ↓
Test
```

مستندات رسمی فعلی برای Bug Extension جریان:

```text
/speckit-bug-assess
/speckit-bug-fix
/speckit-bug-test
```

را معرفی می‌کنند.

---

# 48. Assessing Ideas

حتی قبل از Feature Development نیز می‌توان از Spec Kit برای بررسی یک Idea استفاده کرد.

یعنی:

```text
Idea
 ↓
Research
 ↓
Feasibility
 ↓
Shape
 ↓
Decision
```

نتیجه می‌تواند:

```text
GO
NEEDS CLARIFICATION
KILL
```

باشد.

این بسیار بهتر از این است که:

```text
Idea
 ↓
Code
 ↓
2 days later
 ↓
"Oh, this doesn't make sense."
```

---

# 49. Spec of Specs

برای Featureهای بسیار بزرگ، حتی یک Spec ممکن است بیش از حد بزرگ شود.

در چنین شرایطی Spec Kit مفهوم:

> Spec of Specs

را دارد.

یعنی ابتدا یک Roadmap بزرگ ایجاد می‌شود:

```text
Large Feature
      ↓
Spec A
Spec B
Spec C
Spec D
```

و هر کدام چرخه خودشان را دارند:

```text
Specify
→ Plan
→ Tasks
→ Implement
→ Converge
```

اما این روش باید با احتیاط استفاده شود، چون خود Decomposition نیز هزینه و پیچیدگی ایجاد می‌کند. مستندات رسمی توصیه می‌کنند ابتدا روش‌های ساده‌تر مثل محدود کردن Taskهای هر اجرای Implement یا Delegation را امتحان کنید.

---

# 50. `to-spec` چیست؟

حالا می‌رسیم به لینک دوم:

`mattpocock/skills`

این پروژه مجموعه‌ای از Agent Skills برای Software Engineering است.

Repository:

https://github.com/mattpocock/skills

یکی از Skillهای آن:

```text
/to-spec
```

است.

اما نکته مهم:

> `to-spec` دقیقاً همان Spec Kit نیست.

---

# 51. فلسفه `to-spec`

`to-spec` می‌گوید:

> تصمیم‌ها قبلاً در Conversation گرفته شده‌اند؛ حالا آن‌ها را به یک Spec پایدار تبدیل کن.

طبق مستندات Skill:

```text
to-spec does not interview you.
```

یعنی قرار نیست دوباره از شما یک عالمه سؤال بپرسد.

بلکه از:

```text
Current Conversation
+
Codebase
+
CONTEXT.md
+
ADRs
```

استفاده می‌کند و تصمیم‌های موجود را به Spec تبدیل می‌کند.

---

# 52. تفاوت مهم `to-spec` و Spec Kit

### Spec Kit

بیشتر یک فرآیند کامل است:

```text
Specify
→ Clarify
→ Plan
→ Tasks
→ Implement
→ Converge
```

### to-spec

بیشتر یک Bridge است:

```text
Conversation
      ↓
Decisions
      ↓
Spec
      ↓
Tickets
      ↓
Implementation
```

پس این دو الزاماً رقیب نیستند.

---

# 53. چه زمانی `to-spec` مناسب است؟

طبق مستندات خود Skill:

اگر:

```text
هنوز تصمیم نگرفته‌ایم
```

ابتدا باید فرآیند تصمیم‌گیری/Grilling انجام شود.

اگر:

```text
تصمیم گرفته‌ایم
+
کار در یک Context Window جا می‌شود
```

ممکن است اصلاً Spec لازم نباشد.

اما اگر:

```text
تصمیم گرفته‌ایم
+
کار چند Session طول می‌کشد
```

آن‌وقت:

```text
/to-spec
```

ارزشمند می‌شود.

---

# 54. فلسفه `to-spec`

هدف اصلی:

> **حفظ تصمیم‌ها بعد از تمام شدن Context Window**

مثلاً امروز در یک Conversation تصمیم می‌گیریم:

```text
Use existing repository.
Don't create new abstraction.
Use existing API boundary.
Use one test seam.
Do not modify database schema.
```

اگر فردا Context از بین برود، Agent جدید این تصمیم‌ها را نمی‌داند.

`to-spec` این تصمیم‌ها را تبدیل به Artifact می‌کند.

---

# 55. نکته بسیار مهم درباره `to-spec`

`to-spec` قرار نیست تصمیم جدید اختراع کند.

اگر Spec چیزی می‌گوید که شما هرگز تصمیم نگرفته‌اید:

> این یک Defect است.

این اصل بسیار مهم است.

Spec باید:

```text
Decision Record
```

باشد، نه:

```text
AI Imagination
```

---

# 56. Seam در `to-spec`

یکی از نکات جالب Skill مربوط به Matt Pocock مفهوم:

> Seams

است.

قبل از Spec، محل‌هایی که Feature قرار است از آن‌ها تست شود مشخص می‌شوند.

ترجیح:

```text
Existing seam
```

به:

```text
New seam
```

و ترجیح تعداد Seam کمتر.

ایده:

> Feature باید از بالاترین Boundary معقول قابل تست باشد.

---

# 57. جریان پیشنهادی `mattpocock/skills`

طبق Repository:

```text
grill-with-docs
      ↓
to-spec
      ↓
to-tickets
      ↓
implement
      ↓
code-review
```

و برای کارهای خیلی بزرگ:

```text
wayfinder
```

می‌تواند قبل از Spec وارد شود.

---

# 58. `to-tickets`

بعد از Spec:

```text
/to-tickets
```

Spec را به Ticketهای کوچک‌تر تبدیل می‌کند.

یعنی:

```text
Spec
 ↓
Tracer-bullet tickets
```

و Ticketها می‌توانند dependency/blocking relationship داشته باشند.

---

# 59. `implement`

بعد:

```text
/implement
```

کار تعریف‌شده را می‌سازد.

در این مدل نیز:

```text
Spec
+
Tickets
+
Codebase
```

منبع تصمیم هستند.

---

# 60. Code Review

بعد از Implementation:

```text
/code-review
```

می‌تواند Diff را در مقابل Spec بررسی کند.

این بسیار مهم است.

چون Review فقط نمی‌پرسد:

> "کد خوب است؟"

بلکه:

> "آیا کدی که نوشته شده همان چیزی است که تصمیم گرفته بودیم؟"

---

# 61. مقایسه Spec Kit و Matt Pocock Skills

| موضوع | Spec Kit | Matt Pocock Skills |
|---|---|---|
| هدف | Spec-Driven workflow | Engineering workflow |
| Specification | دارد | دارد |
| Clarification | دارد | در workflow دیگری انجام می‌شود |
| Planning | دارد | دارد/در skills مختلف |
| Tasks | دارد | `to-tickets` |
| Implementation | دارد | `implement` |
| Verification | `converge` | `code-review` |
| Constitution | دارد | Context/ADRs/Project conventions |
| Conversation → Spec | غیرمحور | محور `to-spec` |
| Bug workflow | Extension | Skills ecosystem |
| Idea assessment | Extension | Skills مختلف |
| GitHub integration | قوی | Tracker-oriented |
| Agent independence | بسیار بالا | بسیار بالا |

---

# 62. skills.sh چیست؟

`skills.sh` یک Directory برای Agent Skills است.

https://www.skills.sh/

ایده کلی:

```text
Agent Skills
    ↓
Reusable capabilities
    ↓
Install / discover
    ↓
Use across coding agents
```

این یعنی به جای اینکه تمام Workflow را خودمان در Prompt تعریف کنیم، می‌توانیم Skillهای تخصصی را به Agent اضافه کنیم.

---

# 63. Skill چیست؟

به زبان ساده:

> Skill یک دستورالعمل/توانایی قابل استفاده مجدد برای Agent است.

مثلاً:

```text
to-spec
to-tickets
implement
code-review
```

هر Skill یک workflow مشخص را به Agent یاد می‌دهد.

---

# 64. تفاوت Rule و Skill

این تفاوت برای معماری AI Coding بسیار مهم است.

## Rule

می‌گوید:

```text
Always do X.
Never do Y.
```

مثلاً:

```text
Services must not import stores.
```

## Skill

می‌گوید:

```text
When this type of task happens,
follow this workflow.
```

مثلاً:

```text
When the work spans multiple sessions,
convert the conversation into a spec.
```

بنابراین:

```text
Rules = Constraints

Skills = Procedures

Spec = Intent

Plan = Technical Design

Tasks = Execution Units
```

---

# 65. مدل کامل AI Engineering

یک مدل بسیار کاربردی:

```text
                ┌───────────────┐
                │    HUMAN      │
                │ Intent/Goals  │
                └───────┬───────┘
                        ↓
                ┌───────────────┐
                │     SPEC      │
                │ What + Why    │
                └───────┬───────┘
                        ↓
                ┌───────────────┐
                │    CLARIFY    │
                │ Remove Gaps   │
                └───────┬───────┘
                        ↓
 ┌───────────────┐  ┌───────────────┐
 │ CONSTITUTION  │→ │     PLAN      │
 │ Project Rules │  │ How           │
 └───────────────┘  └───────┬───────┘
                             ↓
                     ┌──────────────┐
                     │    TASKS     │
                     └──────┬───────┘
                            ↓
                     ┌──────────────┐
                     │ IMPLEMENT    │
                     └──────┬───────┘
                            ↓
                     ┌──────────────┐
                     │ CONVERGE     │
                     └──────┬───────┘
                            ↓
                         REVIEW
```

---

# 66. برای پروژه‌های واقعی چه چیزی باید در Constitution باشد؟

پیشنهاد:

```text
1. Architecture
2. Dependency direction
3. Data ownership
4. Validation
5. Error handling
6. Logging
7. Security
8. Authentication
9. Authorization
10. API conventions
11. Naming
12. Testing
13. State management
14. Database rules
15. Migration rules
16. Observability
17. Performance constraints
18. Accessibility
19. File placement
20. Forbidden patterns
```

اما:

> Constitution را بیش از حد بزرگ نکنید.

اگر تبدیل به یک کتاب ۵۰۰ صفحه‌ای شود، Agent هم Context زیادی مصرف می‌کند و ارزش اصلی آن کم می‌شود.

---

# 67. Constitution خوب باید چه ویژگی‌ای داشته باشد؟

### خوب:

```text
Services must not access UI state directly.

All external inputs must be validated.

Repositories own persistence access.

Sensitive information must never be logged.
```

### بد:

```text
The project should generally follow good software engineering
principles and maintain high quality...
```

قانون باید:

```text
Specific
Actionable
Verifiable
```

باشد.

---

# 68. Spec خوب چه ویژگی‌ای دارد؟

Spec خوب:

```text
Focuses on behavior
Defines user outcomes
Contains acceptance criteria
Defines edge cases
Defines important constraints
Documents decisions
Explicitly states out-of-scope behavior
```

Spec نباید از همان ابتدا تبدیل شود به:

```text
Create file X
Add class Y
Use library Z
```

این‌ها بیشتر مربوط به Plan هستند.

---

# 69. Plan خوب چه ویژگی‌ای دارد؟

Plan خوب:

```text
Understands existing architecture
Respects Constitution
Maps requirements to code
Defines boundaries
Defines data flow
Defines contracts
Defines migrations
Defines validation
Defines testing strategy
```

---

# 70. Task خوب چه ویژگی‌ای دارد؟

Task:

```text
Small
Specific
Ordered
Verifiable
Dependency-aware
```

مثلاً:

```text
[ ] Add unique constraint for user_id + normalized_url
```

بهتر از:

```text
[ ] Improve database
```

است.

---

# 71. یک اصل بسیار مهم برای AI Coding

> **Agent نباید مجبور باشد در هر مرحله دوباره تصمیم بگیرد.**

تصمیم باید به شکل Artifact منتقل شود.

```text
Decision
 ↓
Spec
 ↓
Plan
 ↓
Tasks
 ↓
Code
```

هر مرحله باید مرحله قبلی را مصرف کند.

---

# 72. Context Chain

می‌توان کل فرآیند را به این شکل دید:

```text
Human Intent
      ↓
Specification
      ↓
Technical Plan
      ↓
Tasks
      ↓
Implementation
      ↓
Verification
```

هر Artifact یک Context Compression کنترل‌شده است.

به جای اینکه Agent تمام Conversationهای قبلی را بخواند، اطلاعات مهم در Artifactهای مشخص قرار دارد.

---

# 73. چرا این موضوع برای Token مهم است؟

AI Agentها Context محدود دارند.

اگر همه چیز را در Conversation نگه داریم:

```text
Conversation
+
Old prompts
+
Debugging
+
Code
+
Decisions
+
Changes
+
Corrections
```

Context به‌سرعت بزرگ می‌شود.

اما Artifactها می‌توانند Context را ساختاریافته کنند:

```text
Constitution.md
Spec.md
Plan.md
Tasks.md
ADR.md
```

این باعث می‌شود Agent اطلاعات مهم را هدفمندتر دریافت کند.

---

# 74. نکته مهم: Spec نباید جای Code را بگیرد

Spec:

```text
Intent
```

است.

Code:

```text
Implementation
```

است.

اگر Spec شروع کند به توضیح تک‌تک خطوط Code، تبدیل به یک Shadow Codebase می‌شود.

این خطرناک است.

---

# 75. Spec باید در طول زمان زنده بماند

اگر Requirement تغییر کرد:

```text
Spec Update
      ↓
Plan Update
      ↓
Tasks Update
      ↓
Implementation
```

نه:

```text
Code Patch
+
Spec remains outdated
```

چون Spec قدیمی بعدها تبدیل به Context غلط برای Agent می‌شود.

---

# 76. Anti-Pattern: Prompt Patching

یکی از بدترین الگوها:

```text
Prompt 1
 ↓
Code
 ↓
"این را درست کن"
 ↓
Prompt 2
 ↓
Code
 ↓
"این هم خراب شد"
 ↓
Prompt 3
 ↓
Code
 ↓
"این قسمت را برگردان"
```

این فرآیند باعث:

```text
Context Drift
Architecture Drift
Regression
Token Waste
```

می‌شود.

راه بهتر:

```text
Stop
 ↓
Update decision/spec
 ↓
Update plan
 ↓
Update tasks
 ↓
Implement
```

---

# 77. چه زمانی Spec لازم نیست؟

Spec-Driven Development نباید تبدیل به Ceremony شود.

برای یک تغییر بسیار کوچک:

```text
Rename variable
Fix typo
Simple local bug
One-line configuration change
```

ممکن است:

```text
Prompt → Implement → Review
```

کافی باشد.

---

# 78. چه زمانی Spec ارزش زیادی دارد؟

Spec مخصوصاً برای:

```text
New Feature
Cross-module changes
Architecture changes
Database changes
Public API changes
Authentication
Authorization
Payments
Large UI flows
Complex state changes
Multi-agent work
Multi-session work
Team development
Long-lived projects
```

ارزشمند است.

---

# 79. قانون پیشنهادی

هرچه این موارد بیشتر باشند:

```text
Scope ↑
Risk ↑
Team size ↑
Lifetime ↑
Dependencies ↑
```

ارزش Spec بیشتر می‌شود.

---

# 80. Workflow پیشنهادی برای پروژه‌های جدی

برای یک پروژه حرفه‌ای:

```text
1. Understand requirement
2. Explore codebase
3. Produce lightweight preview/wireframe
4. Decide behavior
5. Write Spec
6. Clarify gaps
7. Review Spec
8. Create technical Plan
9. Review Plan
10. Create Tasks
11. Implement
12. Converge
13. Code Review
14. Test
15. Ship
```

---

# 81. جایگاه Design

در پروژه‌هایی که UI دارند، بهتر است Design نیز قبل از Implementation مشخص شود.

مثلاً:

```text
Requirement
    ↓
Low-token Wireframe
    ↓
UX/UI Design
    ↓
Spec
    ↓
Technical Plan
    ↓
Implementation
```

برای UI پیچیده، یک Markdown/ASCII Wireframe بسیار ارزان‌تر از تولید HTML Prototype برای هر Iteration است.

---

# 82. مثال Wireframe

به جای تولید HTML کامل:

```text
┌──────────────────────────────────┐
│ Committee Calendar               │
├──────────────────────────────────┤
│ Periodicity                      │
│ [ Weekly ▼ ]                     │
│                                  │
│ Periodicity Settings             │
│ ┌──────────────────────────────┐ │
│ │ Every [1] week               │ │
│ │ Days: [Mon] [Wed] [Fri]     │ │
│ └──────────────────────────────┘ │
│                                  │
│             [Cancel] [Save]      │
└──────────────────────────────────┘
```

Agent می‌تواند خیلی سریع آن را Review کند.

بعد Design واقعی تولید شود.

---

# 83. جایگاه MCP

MCP می‌تواند Context خارجی را وارد فرآیند کند.

مثلاً:

```text
Figma MCP
GitHub MCP
Database MCP
Browser MCP
Documentation MCP
```

اما MCP خودش جای Spec را نمی‌گیرد.

MCP:

```text
Provides context / capabilities
```

Spec:

```text
Defines intent
```

این دو مکمل هستند.

---

# 84. مثال Figma + Spec

```text
Requirement
   ↓
Spec
   ↓
Design
   ↓
Figma
   ↓
Figma MCP
   ↓
Frontend Agent
   ↓
Existing Design System / Component Library
   ↓
Implementation
```

Agent باید بداند:

> Design را با Component Library موجود پیاده کن، نه اینکه Component جدید از صفر بساز.

این نوع Constraint باید در:

```text
Constitution
```

یا:

```text
Project Rules
```

ثبت شود.

---

# 85. برای Design System

مثلاً:

```text
Rule:

All UI must use FAVA KIT components where an equivalent component exists.

Do not create a new component when an existing FAVA KIT component satisfies the requirement.
```

این Rule بعدها جلوی این رفتار را می‌گیرد:

```text
Figma
 ↓
Agent
 ↓
Creates custom button
 ↓
Creates custom dialog
 ↓
Creates custom input
```

در حالی که همه آن‌ها از قبل وجود داشته‌اند.

---

# 86. ترکیب Rules + Skills + Spec

برای یک پروژه حرفه‌ای می‌توان این معماری را داشت:

```text
                 PROJECT
                    │
        ┌───────────┴───────────┐
        │                       │
     RULES                    SKILLS
        │                       │
  "What not to do"       "How to work"
        │                       │
        └───────────┬───────────┘
                    ↓
                  SPEC
                    ↓
                  PLAN
                    ↓
                 TASKS
                    ↓
               IMPLEMENT
                    ↓
                REVIEW
```

---

# 87. یک مدل بسیار کاربردی برای پروژه‌های شما

برای یک Codebase بزرگ پیشنهاد می‌شود Context را به این لایه‌ها تقسیم کنید:

```text
Layer 1 — Constitution
Project-wide immutable-ish principles

Layer 2 — Architecture Rules
Module boundaries / dependency direction

Layer 3 — Domain Context
Business terminology / domain rules

Layer 4 — Feature Spec
Current feature intent

Layer 5 — Technical Plan
Implementation design

Layer 6 — Tasks
Execution units

Layer 7 — Code
Actual implementation

Layer 8 — Review
Verification against intent
```

---

# 88. اصل Separation of Concerns در AI Development

همان‌طور که در Software Architecture:

```text
UI
Business Logic
Persistence
```

را جدا می‌کنیم، در AI Development هم بهتر است:

```text
Intent
Decision
Design
Execution
Verification
```

را جدا کنیم.

این باعث می‌شود Agent کمتر دچار:

```text
Decision mixing
```

شود.

---

# 89. مهم‌ترین مزیت برای تیم

در تیم چندنفره:

```text
Developer A
Developer B
Developer C
Designer
QA
AI Agent
```

همه باید یک درک مشترک داشته باشند.

Spec تبدیل می‌شود به:

> Shared Contract

نه فقط یک Prompt شخصی.

---

# 90. AI Agent به عنوان Team Member

در تیم AI-First بهتر است Agent را مثل یک Developer جدید ببینیم.

به Developer جدید نمی‌گوییم:

> "این Feature را بزن."

و انتظار نداریم بدون خواندن Codebase و قوانین شرکت همه چیز را درست بفهمد.

بلکه:

```text
Architecture
Documentation
Rules
Domain
Requirement
Acceptance Criteria
```

را به او می‌دهیم.

Agent نیز همین نیاز را دارد.

---

# 91. اشتباه رایج

این تصور:

> "چون AI کد را سریع می‌نویسد، پس بهتر است قبل از آن کمتر فکر کنیم."

در پروژه‌های جدی معمولاً برعکس است.

هرچه Coding سریع‌تر شود:

> **Decision Quality مهم‌تر می‌شود.**

---

# 92. AI سرعت اجرای تصمیم را بالا می‌برد

اگر تصمیم خوب باشد:

```text
Good Decision
     ↓
AI
     ↓
Fast Good Implementation
```

اگر تصمیم بد باشد:

```text
Bad Decision
     ↓
AI
     ↓
Fast Bad Implementation
```

بنابراین AI الزاماً Quality را زیاد نمی‌کند.

AI:

> **سرعت تبدیل Intent به Code را زیاد می‌کند.**

کیفیت Intent هنوز اهمیت حیاتی دارد.

---

# 93. نتیجه اصلی ویدیو

پیام اصلی ویدیو را می‌توان در یک جمله خلاصه کرد:

> **قبل از اینکه AI را سریع‌تر کنیم، باید تصمیم‌های خودمان را شفاف‌تر کنیم.**

---

# 94. نتیجه بررسی ابزارهای فعلی

امروز می‌توان این اکوسیستم را این‌طور دید:

```text
GitHub Spec Kit
    │
    ├── Constitution
    ├── Specify
    ├── Clarify
    ├── Plan
    ├── Tasks
    ├── Implement
    └── Converge

Matt Pocock Skills
    │
    ├── grill-with-docs
    ├── to-spec
    ├── to-tickets
    ├── implement
    ├── code-review
    └── wayfinder

skills.sh
    │
    └── Skill Discovery / Ecosystem
```

---

# 95. پیشنهاد Workflow نهایی

برای یک پروژه حرفه‌ای AI-First، Workflow پیشنهادی:

```text
                    USER REQUEST
                         │
                         ▼
                ┌────────────────┐
                │ CODEBASE       │
                │ EXPLORATION    │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ QUICK PREVIEW  │
                │ / WIREFRAME    │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ SPEC / DECIDE  │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ CLARIFY GAPS   │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ HUMAN REVIEW   │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ TECHNICAL PLAN │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ PLAN REVIEW    │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ TASK BREAKDOWN │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ IMPLEMENT      │
                └───────┬────────┘
                        │
                        ▼
                ┌────────────────┐
                │ CONVERGE       │
                └───────┬────────┘
                        │
                 ┌──────┴──────┐
                 │             │
               GAP           DONE
                 │             │
                 ▼             ▼
               TASKS         REVIEW
                 │
                 └──────► IMPLEMENT
```

---

# 96. Checklist قبل از Implementation

قبل از اینکه Agent اجازه Code زدن داشته باشد:

### Requirement

- [ ] دقیقاً می‌دانیم چه چیزی می‌سازیم؟
- [ ] می‌دانیم چرا می‌سازیم؟
- [ ] User Story مشخص است؟
- [ ] Acceptance Criteria مشخص است؟
- [ ] Out of Scope مشخص است؟

### Ambiguity

- [ ] Authentication مشخص است؟
- [ ] Authorization مشخص است؟
- [ ] Ownership مشخص است؟
- [ ] Duplicate behavior مشخص است؟
- [ ] Error behavior مشخص است؟
- [ ] Edge cases مشخص است؟

### Architecture

- [ ] Existing architecture بررسی شده؟
- [ ] Existing abstractions پیدا شده؟
- [ ] قرار نیست چیزی که قبلاً وجود دارد دوباره ساخته شود؟
- [ ] Dependency direction مشخص است؟

### Data

- [ ] Data model بررسی شده؟
- [ ] Ownership مشخص است؟
- [ ] Constraints مشخص است؟
- [ ] Migration strategy مشخص است؟
- [ ] Data flow مشخص است؟

### Quality

- [ ] Validation مشخص است؟
- [ ] Logging مشخص است؟
- [ ] Error handling مشخص است؟
- [ ] Testing strategy مشخص است؟
- [ ] Security constraints مشخص است؟

### Implementation

- [ ] Plan Review شده؟
- [ ] Tasks کوچک و قابل بررسی هستند؟
- [ ] Dependencyها مشخص هستند؟

---

# 97. چه چیزهایی را نباید به Agent واگذار کنیم؟

در پروژه‌های مهم بهتر است Human همچنان مالک تصمیم‌های زیر باشد:

```text
Business rules
Data ownership
Security model
Authentication model
Authorization model
Critical database design
Public API contracts
Architecture boundaries
Major dependencies
Irreversible migrations
Product behavior
Important UX decisions
```

Agent می‌تواند پیشنهاد بدهد.

اما تصمیم نهایی باید کنترل شود.

---

# 98. چه چیزهایی را Agent بهتر انجام می‌دهد؟

```text
Boilerplate
CRUD implementation
Mechanical refactoring
Test scaffolding
File creation
Migration implementation
Type generation
Adapter implementation
Repetitive transformations
Code search
Dependency tracing
Task execution
Consistency checks
```

---

# 99. یک قانون عملی برای استفاده از AI

> **Human owns decisions. Agent owns execution.**

اما این هم مطلق نیست.

مدل بهتر:

```text
Human:
Intent + Constraints + Critical Decisions

Agent:
Research + Proposal + Plan + Implementation + Verification

Human:
Review + Approval
```

---

# 100. مهم‌ترین درس

اگر فقط یک نکته از Spec-Driven Development بخواهیم یاد بگیریم:

> **AI Coding را از "کدنویسی با Prompt" به "مهندسی نرم‌افزار با Artifactهای قابل بررسی" تبدیل کنیم.**

یعنی:

```text
Prompt
```

دیگر مرکز فرآیند نیست.

مرکز فرآیند می‌شود:

```text
Intent
↓
Decision
↓
Spec
↓
Plan
↓
Tasks
↓
Code
↓
Verification
```

---

# 101. منابع

## GitHub Spec Kit

Repository:

https://github.com/github/spec-kit

Documentation:

https://github.github.com/spec-kit/

Quick Start:

https://github.github.com/spec-kit/quickstart.html

Spec of Specs:

https://github.github.com/spec-kit/concepts/spec-of-specs.html

---

## Matt Pocock Skills

Repository:

https://github.com/mattpocock/skills

`to-spec`:

https://github.com/mattpocock/skills/blob/main/docs/engineering/to-spec.md

`to-spec` Skill:

https://github.com/mattpocock/skills/blob/main/skills/engineering/to-spec/SKILL.md

---

## Agent Skills Directory

https://www.skills.sh/

---

# 102. خلاصه نهایی

### بدون Spec

```text
Prompt
 ↓
Agent assumptions
 ↓
Code
 ↓
Test
 ↓
Fix
 ↓
More assumptions
 ↓
More code
 ↓
Architecture drift
```

### با Spec-Driven Development

```text
Intent
 ↓
Spec
 ↓
Clarify
 ↓
Human Review
 ↓
Plan
 ↓
Tasks
 ↓
Implement
 ↓
Converge
 ↓
Review
```

### با Project Rules

```text
Constitution
      +
Spec
      +
Codebase
      ↓
Plan
      ↓
Tasks
      ↓
Implementation
```

### با Agent Skills

```text
Rules
 +
Skills
 +
Specs
 +
Codebase
      ↓
AI Engineering Workflow
```

---

# Final Principle

> **AI نباید جای Software Engineering را بگیرد؛ باید Software Engineering را سریع‌تر، قابل تکرارتر و قابل کنترل‌تر کند.**

هرچه Agent قدرتمندتر می‌شود، اهمیت این موارد بیشتر می‌شود:

```text
Architecture
+
Data Modeling
+
Requirements
+
Specifications
+
Boundaries
+
Review
+
Verification
```

و هدف نهایی این نیست که:

> "AI بیشتر کد بنویسد."

هدف این است که:

> **AI دقیقاً همان نرم‌افزاری را بسازد که ما تصمیم گرفته‌ایم بسازیم، با همان Architecture، همان Rules و همان رفتار مورد انتظار.**