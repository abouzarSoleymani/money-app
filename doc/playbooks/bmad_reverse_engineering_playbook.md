# راهنمای جامع مهندسی معکوس و بازنویسی نرم‌افزار با متد BMad
## (Clean-Room Reverse Engineering & Rebuild Playbook)

این راهنما فرآیند استاندارد مواجهه با کدهای حجیم، مبهم یا مهندسی‌معکوس‌شده (Decompiled / Obfuscated / Legacy) و تبدیل آن‌ها به یک سند مشخصات بدون ابهام (SPEC) و سپس ساخت یک اپلیکیشن مدرن، تمیز و استاندارد را با استفاده از متدولوژی **BMad** تشریح می‌کند.

---

## ۱. اصل بنیادین: مهندسی معکوس اتاق تمیز (Clean-Room)

> [!IMPORTANT]
> **قانون طلایی:** هرگز کدهای قدیمی را خط‌به‌خط بازنویسی یا کپی نکنید.  
> هدف ما استخراج **«رفتار، قوانین بیزینس و قراردادهای داده»** است؛ نه ساختار کد یا باگ‌های قدیمی.

```mermaid
flowchart TD
    subgraph Analysis["پروژه تحلیل (legacy-analysis)"]
        A["کد قدیمی و مبهم (legacy/)"] -->|Batch Scanning| B["استخراج لاجیک و قوانین"]
        B -->|تگ‌گذاری قطعی/نامشخص| C["مستندات ماژولار (docs/spec/)"]
        C -->|تلفیق با bmad-spec| D["سند نهایی SPEC.md"]
        D -->|Blind Test| E["اعتبارسنجی کور سند"]
    end

    subgraph Build["پروژه ساخت اپ جدید (new-app)"]
        D -.->|فقط کپی سند SPEC.md| F["معماری جدید (bmad-architecture)"]
        F --> G["شکست کار (Epics & Stories)"]
        G --> H["اسپرینت و پیاده‌سازی (bmad-build)"]
        H --> I["محصول تمیز و مدرن"]
    end

    style Analysis fill:#f8f9fa,stroke:#dee2e6
    style Build fill:#e8f4fd,stroke:#0d6efd
```

---

## ۲. ساختار دایرکتوری‌ها

دو پوشه کاملاً مجزا در سیستم ایجاد کنید تا هوش مصنوعی به هیچ وجه نتواند از کدهای کثیف قدیمی در اپ جدید کپی کند:

```text
my-product-migration/
├── legacy-analysis/          # پروژه تحلیل و مهندسی معکوس
│   ├── legacy/               # کدهای سورس قدیمی (فقط خواندنی)
│   └── docs/
│       └── spec/             # تمامی فایل‌های وضعیت و مشخصات استخراج‌شده
│           ├── progress.md
│           ├── glossary.md
│           ├── open-questions.md
│           ├── data-model.md
│           ├── modules/
│           └── SPEC.md
│
└── new-app/                  # پروژه ساخت اپ جدید
    └── docs/
        └── spec/             # فقط سند نهایی SPEC.md به اینجا کپی خواهد شد
```

---

## ۳. مراحل اجرایی گام‌به‌گام

### گام اول: راه‌اندازی پروژه تحلیل
وارد پوشه تحلیل شده و ابزار BMad را نصب کنید:
```bash
cd legacy-analysis
npx bmad-method install
```
*(ماژول BMM و ابزار AI مورد نظر خود را انتخاب کنید).*

---

### گام دوم: اسکن و نقشه‌برداری اولیه
ابتدا ساختار دایرکتوری‌ها، نقاط ورود و تکنولوژی‌ها را نقشه‌برداری کنید:

> [!NOTE]
> مهارت قدیمی `bmad-document-project` منسوخ شده و اکنون با **`bmad-project-context`** جایگزین شده است.

**پرامپت اجرایی:**
```text
Scan legacy/ and document the project structure. Focus only on discovering entry points, module boundaries, tech stack, and data stores. Use this as an initial discovery map only.
```

---

### گام سوم: استخراج عمیق ماژولار و دسته‌ای (Batch Extraction)
هوش مصنوعی ظرفیت محدودی در حافظه چت دارد. تمام وضعیت پروژه باید در فایل‌های Markdown ذخیره شود.

#### ۱. پرامپت آغازین (فهرست‌برداری و برنامه‌ریزی):
```text
Context: The 'legacy/' directory contains a reverse-engineered codebase that is large, obfuscated, and complex.
Goal: Produce a clean-room, trustworthy functional and behavioral specification so an engineering team can build the new app without ever seeing the legacy code.

Rules:
1. Keep ALL progress and states in markdown files inside docs/spec/. Do not rely on chat memory.
2. Accuracy over speed. Never guess silently.
3. Tag every extracted rule/statement as [CERTAIN], [LIKELY], or [UNCLEAR].
4. For deobfuscated or guessed names, propose clear domain names and log them into docs/spec/glossary.md.
5. Log all unknowns into docs/spec/open-questions.md with file, line, and suggested runtime verification method.

STEP 1: Inventory & Batching
- Create docs/spec/progress.md with a list of all files/modules grouped into batches of 5-10 files, sorted by priority (Core/Domain first, Helpers/UI last).
- Set status for each file: [ ] unread, [~] in-progress, [x] verified.
- Stop and wait for my confirmation before reading files.
```

#### ۲. پرامپت اجرای هر Batch:
```text
Process Batch [X] from docs/spec/progress.md.
Read files completely and update:
- docs/spec/modules/<module_name>.md (purpose, inputs, outputs, validation rules, state machines, pseudo-code)
- docs/spec/data-model.md (entities, properties, types, relations)
- docs/spec/glossary.md (mapping obfuscated names to domain terms)
- docs/spec/open-questions.md (ambiguities and runtime test proposals)

Mark processed files as [x] in progress.md.
```

> [!TIP]
> هر ۲ الی ۳ Batch یک بار، یک گفتگوی (Session) جدید باز کنید تا کانتکست هوش مصنوعی همیشه سبک و دقیق باقی بماند.

---

### گام چهارم: تجمیع در سند واحد با `bmad-spec`
پس از بررسی همه فایل‌ها و تیک خوردن تمام موارد در `progress.md`:

**پرامپت ساخت سند نهایی:**
```text
Run bmad-spec to distill all module specifications into a consolidated docs/spec/SPEC.md. Include the SPEC kernel: domain entities, state machines, business invariants, API/UI contracts, validation rules, and error conditions.
```

---

### گام پنجم: تست کور و اعتبارسنجی سند (Blind Validation)
در یک سشن کاملاً جدید و **بدون هیچ‌گونه دسترسی به پوشه `legacy/`**:

**پرامپت تست کور:**
```text
Read ONLY the documents in docs/spec/.
Assume you are a Senior Developer assigned to rebuild Module [Name] from scratch.

1. List every question you cannot answer from this specification.
2. Identify every missing data type, ambiguous business rule, or unclear flow.
3. Rate the "Rebuild Readiness" from 1 to 10.
Do NOT guess anything.
```

*هر سوالی که مطرح شد را به `open-questions.md` اضافه کنید و با تست در محیط واقعی کد قدیمی برطرف نمایید.*

---

### گام ششم: ساخت نرم‌افزار جدید (`new-app`)
پوشه `legacy-analysis` را ببندید و وارد پروژه جدید شوید:

1. کپی سند نهایی:
   ```bash
   mkdir -p new-app/docs/spec
   cp legacy-analysis/docs/spec/SPEC.md new-app/docs/spec/
   ```
2. راه‌اندازی BMad در پروژه جدید:
   ```bash
   cd new-app
   npx bmad-method install
   ```
3. اجرای چرخه توسعه استاندارد:
   * **طراحی معماری:** با مهارت `bmad-architecture` ساختار مدرن (مثلاً Clean Architecture یا Angular Standalone) را تعریف کنید.
   * **شکست کار:** با `bmad-create-epics-and-stories` تسک‌های مشخص و قابل تست استخراج کنید.
   * **برنامه‌ریزی اسپرینت:** با `bmad-sprint-planning` وابستگی‌ها و اولویت‌ها را مشخص کنید.
   * **پیاده‌سازی تمیز:** استوری‌ها را با **`bmad-build`** پیاده‌سازی و با **`bmad-review`** بررسی نمایید.

---

## ۴. چک‌لیست موفقیت (Quality Checklist)

- [ ] آیا کد قدیمی از پروژه جدید ایزوله شده است؟
- [ ] آیا تمام پیشرفت‌ها در `progress.md` مکتوب است؟
- [ ] آیا هیچ حدس و گمانی بدون برچسب `[UNCLEAR]` یا `[LIKELY]` ثبت نشده است؟
- [ ] آیا سند SPEC تست کور (Blind Validation) را با موفقیت پاس کرده است؟
- [ ] آیا معماری جدید بر اساس نیازمندی‌های استخراج‌شده ساخته شده است نه بر اساس خطوط کد قبلی؟
