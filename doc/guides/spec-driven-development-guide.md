# راهنمای کامل Spec-Driven Development و GitHub Spec Kit

> این داکیومنت خلاصه‌ای کاربردی از ویدیوی آموزشی «GitHub Spec Kit و Spec-Driven Development» به‌علاوه بررسی لینک‌های مرتبط (spec-kit، mattpocock/skills و skills.sh) است. توجه: ابزار Spec Kit در حال توسعه‌ی فعاله و بعضی از دستورات نسبت به زمان ضبط ویدیو تغییر کرده‌اند (مثلاً نام‌گذاری از `/specify` به `/speckit.specify` تغییر کرده و دستورات جدیدی مثل `/speckit.converge` اضافه شده). در ادامه، هم روند مفهومی ویدیو و هم وضعیت به‌روز ابزار آورده شده.

---

## ۱. مشکلی که Spec-Driven Development حل می‌کند

وقتی مستقیم یک پرامپت (حتی طولانی و دقیق) به یک ایجنت کدنویسی می‌دیم:

- ایجنت به خاطر نداشتن اطلاعات کافی، مجبور می‌شه **فرض** بزنه (auth داریم یا نه؟ چند نفر یوزر داریم؟ ساختار دیتا چیه؟...).
- این فرض‌ها معمولاً با چیزی که واقعاً مدنظرمون بوده فرق داره.
- تازه وقتی خروجی رو تست می‌کنیم متوجه اشتباه‌ها می‌شیم؛ اصلاح کردن این مرحله هزینه‌بره و هر دور اصلاح، کیفیت کد رو معمولاً پایین‌تر می‌بره.
- ایجنت هیچ «حافظه‌ی نهادی» (context) از چرایی تصمیم‌های قبلی پروژه نداره؛ برای همین در تغییرات بعدی یا فیکس باگ ممکنه بدون اطلاع، فیچرهای دیگه رو خراب کنه.

**راه‌حل:** قبل از نوشتن کد، یک فرایند ساختاریافته طی می‌کنیم:
**اصول پروژه → مشخصات (Spec) → پلن فنی → تسک‌ها → پیاده‌سازی**

این دقیقاً همون چیزیه که GitHub Spec Kit پیاده‌سازی می‌کنه.

---

## ۲. GitHub Spec Kit چیست؟

**Spec Kit** یک ابزار متن‌باز از تیم GitHub است (بیش از ۱۳۰ هزار استار) که با بیش از ۳۰ ایجنت کدنویسی کار می‌کنه: GitHub Copilot، Claude Code، Cursor، Codex، Gemini CLI، Windsurf و غیره.

فلسفه‌ی اصلیش:
- **Intent-driven development**: مشخصات («چی» و «چرا») قبل از پیاده‌سازی («چطور») تعریف می‌شن.
- **Rich specification**: مشخصات با قواعد سازمانی (constitution) نوشته می‌شن.
- **چندمرحله‌ای بودن**، به‌جای تولید یک‌باره‌ی کد از روی یک پرامپت.
- Spec Kit خودش هم با همین روش توسعه داده می‌شه (dogfooding).

### نصب

```bash
uv tool install specify-cli --from git+https://github.com/github/spec-kit.git@vX.Y.Z
# یا از PyPI:
uv tool install specify-cli
```

پیش‌نیازها: Linux/macOS/Windows، ابزار [uv](https://docs.astral.sh/uv/) یا pipx، Python 3.11+، Git.

### شروع پروژه

```bash
specify init my-project --integration copilot   # یا claude, cursor-agent, ...
cd my-project
```

برای محیط‌های بدون کیبورد تعاملی (مثل CI):

```bash
specify init my-project --non-interactive --ignore-agent-tools
```

---

## ۳. جریان کاری اصلی (Core Workflow)

بعد از `specify init`، ایجنت شما به دستورات اسلش زیر دسترسی پیدا می‌کنه (در حالت skills برای بعضی ایجنت‌ها این‌ها به شکل skill نصب می‌شن، نه slash-command):

| مرحله | دستور | کاربرد |
|---|---|---|
| ۰ | `/speckit.constitution` | تعریف/به‌روزرسانی اصول حاکم بر پروژه (یک‌بار در ابتدای پروژه) |
| ۱ | `/speckit.specify` | تعریف اینکه چی می‌خوایم بسازیم (نیازمندی‌ها و user story) |
| (اختیاری) | `/speckit.clarify` | پرسیدن سوالات برای پر کردن گپ‌های مشخصات، قبل از plan |
| ۲ | `/speckit.plan` | ساخت پلن فنی پیاده‌سازی با stack و معماری انتخابی شما |
| ۳ | `/speckit.tasks` | شکستن پلن به تسک‌های قابل‌اجرا |
| (اختیاری) | `/speckit.analyze` | بررسی هم‌خوانی بین spec/plan/tasks قبل از implement |
| ۴ | `/speckit.implement` | اجرای تمام تسک‌ها و نوشتن کد بر اساس پلن |
| ۵ | `/speckit.converge` | مقایسه‌ی کدبیس واقعی با spec/plan/tasks و افزودن کارهای باقی‌مونده به‌عنوان تسک جدید |

> نکته‌ی مهم: مراحل ۴ و ۵ رو تا وقتی که `/speckit.converge` بگه **Converged** تکرار می‌کنید.

### دستورات اختیاری دیگر

| دستور | کاربرد |
|---|---|
| `/speckit.checklist` | ساخت چک‌لیست‌های کیفیت برای بررسی کامل بودن و شفافیت نیازمندی‌ها («یونیت‌تست برای متن انگلیسی») |
| `/speckit.taskstoissues` | تبدیل تسک‌ها به GitHub Issues برای پیگیری |

---

## ۴. فایل کانستیتیوشن (Constitution) — «کتاب آسمانی پروژه»

با دستور `/speckit.constitution` یک فایل در مسیر `.specify/memory/constitution.md` ساخته می‌شه که شامل قواعد کلی و ثابت پروژه‌ست: نحوه‌ی اعتبارسنجی داده (validation)، لاگینگ، مدیریت خطا (error handling)، جریان داده و امثال آن.

مثال دستور:
```
/speckit.constitution Create principles focused on code quality, testing standards, user experience consistency, and performance requirements
```

هر بار که ایجنت قراره فیچر جدیدی بسازه یا باگی رو فیکس کنه، اول این فایل رو می‌خونه و طبق اون تصمیم می‌گیره — یعنی دیگه از صفر شروع نمی‌کنه.

می‌تونید مستقیم فایل رو ادیت کنید یا دوباره با دستور constitution چیز جدیدی بهش اضافه کنید (مثلاً «لاگینگ اکشن‌ها برای دیباگ»).

---

## ۵. مشخصات فیچر (Spec) — فایل‌های داخل `specs/`

با اجرای `/speckit.specify`، یک پوشه‌ی جدید داخل `specs/` ساخته می‌شه که شامل:
- یک فایل **spec.md** (نوعی BRD/PRD ساده): user story، انتظار خروجی، **Acceptance Criteria** (چه موقع یک کار موفق حساب می‌شه).
- یک **checklist**.

می‌تونید مستقیم داخل این فایل، سناریوهای جدید («Given/When/Then») اضافه کنید یا دوباره دستور `/speckit.specify` رو با توضیح تغییر صدا بزنید تا فایل رو آپدیت کنه.

### `/speckit.clarify` — پرکردن گپ‌ها قبل از پلن

این دستور مهم‌ترین ابزار برای جلوگیری از فرض‌های اشتباه ایجنته. کاری که می‌کنه:
- تک‌تک نکاتی که راجع بهش صحبت نشده رو (مثل authentication، شناسایی کاربر، رفتار در برخورد با داده‌ی تکراری) از شما می‌پرسه.
- بر اساس جواب شما، فایل spec رو زنده به‌روزرسانی می‌کنه.
- در پایان تعداد نکات باز/بسته‌شده رو گزارش می‌ده (مثلاً «۱۶ از ۱۶ آماده‌ی برنامه‌ریزی»).

توصیه می‌شه همیشه قبل از `/speckit.plan` این دستور اجرا بشه.

---

## ۶. پلن فنی (`/speckit.plan`)

در این مرحله ایجنت:
- فایل constitution، فایل spec و کد فعلی رو با هم مقایسه می‌کنه.
- یک **پلن تکنیکال** می‌سازه: خلاصه‌ی پروژه، ساختار پوشه‌ها، تکنولوژی‌ها و وابستگی‌ها، نحوه‌ی تست.
- یک فایل **contract** هم می‌سازه که فرمت API ها و مدل داده (Data Model) رو مشخص می‌کنه — طبق ویدیو، دیتا مدل مهم‌ترین بخش هر پروژه‌ست و ارزش داره روش وقت بذارید (حتی به‌صورت دستی).

مثال دستور:
```
/speckit.plan The application uses Vite with minimal number of libraries. Use vanilla HTML, CSS, and JavaScript as much as possible. Images are not uploaded anywhere and metadata is stored in a local SQLite database.
```

---

## ۷. تسک‌ها و پیاده‌سازی

- `/speckit.tasks` پلن رو به تسک‌های ریز و مرحله‌به‌مرحله تقسیم می‌کنه (مثلاً: ساخت ساختار پوشه‌ها → اتصال دیتابیس → پیاده‌سازی هر user story → validation/polish) و در فایل `tasks.md` ذخیره می‌کنه.
- `/speckit.implement` تمام تسک‌ها رو یکی‌یکی اجرا و تیک می‌زنه، و در پایان گزارش می‌ده که همه چیز پیاده و تست شده.
- `/speckit.analyze` (اختیاری، قبل از implement): هم‌خوانی بین spec، plan و tasks رو چک می‌کنه.

---

## ۸. سفارشی‌سازی Spec Kit: Extensions، Presets و Bundles

Spec Kit سه لایه‌ی سفارشی‌سازی داره:

| هدف | ابزار |
|---|---|
| اضافه‌کردن دستور/قابلیت کاملاً جدید (مثل یکپارچگی با Jira) | **Extension** |
| تغییر فرمت خروجی spec/plan/tasks (مثل الزامات رگولاتوری یا زبان دیگر) | **Preset** |
| فراهم‌کردن یک ست کامل و آماده برای یک نقش خاص (PM، Business Analyst، Developer، Security Researcher) با یک دستور | **Bundle** |

```bash
specify extension search
specify extension add <extension-name>

specify preset search
specify preset add <preset-name>

specify bundle search [<query>]
specify bundle install <bundle-id>
```

### افزونه‌های آماده‌ی جالب

- **Bug extension** (`specify extension add bug`): جریان کاری مشخص برای فیکس باگ به‌صورت **assess → fix → test**:
  ```
  /speckit-bug-assess "<bug report>" slug=login-crash
  /speckit-bug-fix slug=login-crash
  /speckit-bug-test slug=login-crash
  ```
- **Assess extension** (`specify extension add assess`): برای سنجش یک ایده‌ی خام قبل از تبدیل به پروژه، با خروجی go / needs-clarification / kill:
  ```
  /speckit-assess-intake "<idea>" slug=offline-mode
  /speckit-assess-research slug=offline-mode
  /speckit-assess-define slug=offline-mode
  /speckit-assess-shape slug=offline-mode
  /speckit-assess-decide slug=offline-mode
  ```
  (اگر تصمیم "go" بود، می‌تونید مستقیم برید سراغ `/speckit.specify`.)

---

## ۹. برای چه پروژه‌هایی مناسبه؟

طبق ویدیو:
- برای **تیم‌های بزرگ‌تر** که چند نفر روی یک پروژه کار می‌کنن، بسیار ارزشمنده چون خروجی یکپارچه‌تر و هم‌راستا با قواعد تیم می‌ده.
- برای پروژه‌هایی که قراره واقعاً محصول بشن، نگهداری بشن و روشون کار طولانی‌مدت انجام بشه.
- برای کسی که صرفاً می‌خواد سریع یه چیز کوچیک تست کنه، شاید سربار اضافی حساب بشه — ولی حتی برای Solo Developer هم کیفیت خروجی به‌شکل قابل‌توجهی بهتر از پرامپت‌نویسی ساده‌ست.
- Spec Kit همچنین برای **فیکس باگ** و **ارزیابی feasibility ایده‌ها** (نه فقط ساخت فیچر جدید) هم قابل استفاده‌ست.
- می‌تونید Spec Kit رو روی پروژه‌های از قبل موجود (brownfield) هم اضافه کنید؛ فقط باید مستندات اولیه (constitution و غیره) رو خودتون بنویسید. برای این حالت، Spec Kit یک راهنمای مخصوص «Evolving Specs» هم داره.

---

## ۱۰. ابزارهای مکمل که در پست اشاره شده

### الف) `mattpocock/skills` — «Skills for Real Engineers»

مجموعه‌ای از Agent Skillها از Matt Pocock که مکمل ایده‌ی spec-driven development هستن، مخصوصاً برای رفع مشکل «هیچ‌کس دقیقاً نمی‌دونه چی می‌خواد» (نقل از کتاب Pragmatic Programmer).

نصب:
```bash
npx skills@latest add mattpocock/skills
```
این دستور فایل‌های اسکیل رو به‌صورت فایل معمولی داخل ریپازیتوری شما می‌نویسه که مالکشون خودتونید و می‌تونید ادیتشون کنید؛ آپدیت‌های بعدی با `npx skills update` گرفته می‌شه، نه به‌صورت خودکار.

بعضی از اسکیل‌های کلیدی این مجموعه (که با روش کار در ویدیو هم‌راستاست):

| اسکیل | کاربرد |
|---|---|
| `to-spec` (قبلاً `to-prd`) | یک مکالمه‌ی قبلاً انجام‌شده با ایجنت رو مستقیم تبدیل به یک Spec ساختاریافته می‌کنه و به issue tracker پروژه (GitHub/Linear/فایل محلی) پابلیش می‌کنه؛ برخلاف clarify، این ابزار سوال جدید نمی‌پرسه — فرض بر اینه که تصمیم‌گیری قبلاً در مکالمه انجام شده |
| `grill-me` | با پرسش‌های پیوسته، یک پلن یا طراحی رو تا حل‌شدن تمام شاخه‌های تصمیم زیر سوال می‌بره (شبیه به `/speckit.clarify` ولی مستقل از Spec Kit) |
| `to-issues` | یک پلن/spec/PRD رو به Issueهای مستقل و قابل واگذاری (vertical slice) در گیت‌هاب می‌شکنه |
| `tdd` | توسعه با چرخه‌ی Red-Green-Refactor، فیچر یا باگ‌فیکس رو تکه‌تکه (vertical slice) پیش می‌بره |
| `triage-issue` | بررسی یک باگ در کدبیس، پیدا کردن ریشه، و ثبت Issue همراه با پلن فیکس مبتنی بر TDD |
| `improve-codebase-architecture` | پیدا کردن نقاط قابل بهبود معماری، بر اساس زبان دامنه در `CONTEXT.md` و تصمیمات ثبت‌شده در `docs/adr/` |
| `design-an-interface` | تولید چند طراحی رابط کاملاً متفاوت برای یک ماژول با استفاده از sub-agentهای موازی |
| `setup-pre-commit` | راه‌اندازی Husky pre-commit با lint-staged، Prettier، type checking و تست |

### ب) `skills.sh` — رجیستری/پکیج‌منیجر متن‌باز برای Agent Skills

`skills.sh` همون نقشی رو برای «Skillهای ایجنت‌های AI» بازی می‌کنه که npm برای پکیج‌های جاوااسکریپت بازی می‌کنه.

```bash
# پیدا کردن اسکیل مناسب یک کار
npx skills find "browser testing"

# نصب یک اسکیل خاص
npx skills add owner/repo --skill skill-name

# نصب همه‌ی اسکیل‌های یک ریپو
npx skills add owner/repo

# دیدن اسکیل‌های نصب‌شده
npx skills list
```

نکات مهم:
- اسکیل‌ها معمولاً داخل `.claude/skills/` (یا معادل آن برای سایر ایجنت‌ها) نصب می‌شن.
- رجیستری کاملاً community-driven است؛ توصیه می‌شه قبل از نصب یک اسکیل ناشناس، تعداد استار مخزن گیت‌هابش رو چک کنید (زیر ۱۰۰ استار = با احتیاط استفاده بشه).
- منابع شناخته‌شده و معتبرتر: `vercel-labs/agent-skills`، `anthropics/skills`، `mattpocock/skills`.

---

## ۱۱. جمع‌بندی: چرا این‌ روند در بلندمدت هزینه‌ی کمتری داره؟

1. **حدس و گمان بین انسان و ایجنت کم می‌شه** چون قبل از کد زدن، همه‌ی گپ‌ها با `/speckit.clarify` پر می‌شن.
2. **کانتکست پایدار پروژه** (constitution + specs قدیمی) باعث می‌شه ایجنت در تغییرات بعدی، تصمیم‌های بهتری بگیره و فیچرهای دیگه رو خراب نکنه.
3. **خروجی یکپارچه‌تر** بین اعضای تیم مختلف، چون همه از یک قانون مرکزی (constitution) پیروی می‌کنن.
4. هزینه‌ی این روش، **زمان بیشتر در ابتدای کار** است؛ ولی طبق تجربه‌ی گفته‌شده در ویدیو، جلوی نوشتن دوباره‌ی کد، افت کیفیت در پرامپت‌های پیاپی، و مرور دستی مکرر رو می‌گیره.
5. تمرکز ویژه روی **مدل داده (Data Model)**: صرف‌نظر از کیفیت بک‌اند، اگر ساختار داده تمیز و درست طراحی شده باشه، پروژه در بلندمدت قابل نگهداری‌تره.

---

## منابع

- GitHub Spec Kit: https://github.com/github/spec-kit
- مستندات کامل روش‌شناسی: https://github.com/github/spec-kit/blob/main/spec-driven.md
- سایت مستندات: https://github.github.io/spec-kit/
- Matt Pocock Skills: https://github.com/mattpocock/skills
- رجیستری Skills: https://skills.sh/
