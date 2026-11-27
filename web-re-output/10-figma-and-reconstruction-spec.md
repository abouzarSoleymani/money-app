# 📐 مشخصات بازسازی و طراحی مستقل از فریمورک فیگما (Figma & Framework-Independent Reconstruction Spec)

> **سند مرجع:** `web-re-output/10-figma-and-reconstruction-spec.md`  
> **فاز تدوین:** `WRE-3` (Reconstruction Specification & Story Generation)  
> **سامانه مرجع:** وب‌اپلیکیشن ریزخرج (`RizKharj` - `https://rizkharj.com/app/?lang=fa`)  
> **معماری پیاده‌سازی هدف:** React 19 + TypeScript + Vite + Tailwind CSS (حالت Retrofit در `src/`)  
> **قراردادهای ذخیره‌سازی:** Local-First IndexedDB (`dbname: "rizkharj"`, `meta.v = 7`)

---

## ۱. ساختار سلسله‌مراتبی بازسازی (Route -> Layout -> Components -> Forms -> States -> Interactions)

```mermaid
graph TD
    AppShell["App Shell & Navigation Container"] --> Header["Header (Total Balance, Eye Toggle, Lang Switcher)"]
    AppShell --> ViewArea["Active View Area"]
    AppShell --> BottomNav["Bottom Nav (Mobile) / Sidebar (Desktop)"]
    AppShell --> Modals["Global Modal Layer"]

    ViewArea --> RTE001["RTE-001: Dashboard"]
    ViewArea --> RTE002["RTE-002: Transactions & Calendar"]
    ViewArea --> RTE003["RTE-003: Reports & Trends"]
    ViewArea --> RTE004["RTE-004: Settings & Accounts"]
    
    Modals --> RTE005["RTE-005: Onboarding Tour Overlay"]
    Modals --> RTE006["RTE-006: PIN Lock Screen"]
    Modals --> FRM001["FRM-001: New Transaction Modal"]
    Modals --> FRM002["FRM-002: Add Account Modal"]
    Modals --> FRM003["FRM-003: Add Category Modal"]
```

---

## ۲. مشخصات سیستم چیدمان و گرید (Layout & Grid System)

### ۲.۱ ساختار ویوپورت‌ها و ابعاد مرجع
* **دسکتاپ (Desktop 1440x900 - `ENV-001`):**
  - کانتینر مرکزی: `max-w-7xl mx-auto px-6 py-8`
  - چیدمان منو: نوار کناری ثابت (Sidebar) در سمت راست در حالت راست‌به‌چپ (`w-64 border-inline-end`).
  - فضای کاری تنظیمات و داشبورد: گرید ۲ ستونه (`grid grid-cols-12 gap-6`).
  - اورفلو افقی: دقیقا `0 px` (تأییدشده در تمامی ۶ روت).
* **تبلت (Tablet 768x1024 - `ENV-002`):**
  - کانتینر: `px-4 py-6`
  - کارت‌های داده تمام‌عرض با حاشیه نرم (`rounded-2xl`).
* **موبایل (Mobile 390x844 - `ENV-003`):**
  - نوار پایین صفحه: `fixed bottom-0 inset-x-0 h-16 bg-white/90 backdrop-blur-md border-t border-slate-200 z-40`
  - چیدمان دسته‌بندی‌ها و دکمه‌ها: طراحی ارگونومیک انگشت شست با اهداف لمسی حداقل `44x44 px`.

---

## ۳. توکن‌های طراحی، تایپوگرافی و پالت رنگی (Design Tokens & Color Palette)

### ۳.۱ توکن‌های رنگی (`design-tokens.json`)
* **رنگ‌های بنیادین پس‌زمینه:**
  - سطح اصلی اپلیکیشن: `#f8fafc` (Tailwind `slate-50`)
  - کارت‌ها و مدال‌ها: `#ffffff` (سفید خالص با سایه `shadow-sm`)
  - حاشیه‌ها و تفکیک‌کننده‌ها: `#e2e8f0` (Tailwind `slate-200`)
* **رنگ‌های معنایی مالی:**
  - موجودی / رنگ برند اولیه: `#0284c7` (Tailwind `sky-600`)
  - درآمد (Income): `#10b981` (Tailwind `emerald-500`)
  - هزینه (Expense): `#ef4444` (Tailwind `red-500`)
  - انتقال و بدهی: `#8b5cf6` (Tailwind `violet-500`)

### ۳.۲ تایپوگرافی و فونت دوزبانه
* **فونت فارسی:** `Vazirmatn`, sans-serif (بارگذاری محلی از `public/fonts/`).
* **قانون عدم فاصله در حروف فارسی:** `letter-spacing: 0` (`tracking-normal`) در تمامی المان‌های متنی فارسی الزامی است.
* **ارقام و تاریخ‌ها:**
  - زبان `fa-IR`: نمایش ارقام فارسی (`۰-۹`) و جداکننده هزارگان کامای فارسی (`٬`).
  - زبان `en-US`: نمایش ارقام لاتین (`0-9`) و جداکننده استاندارد (`،`).

---

## ۴. مشخصات مؤلفه‌های اشتراکی (Shared Components Specification)

| شناسه مؤلفه | نام کامپوننت | مکان پیاده‌سازی در `src/` | ورودی‌ها و Props | وضعیت انطباق با رفرنس |
| :---: | :--- | :--- | :--- | :--- |
| `CMP-001` | BalanceCard | `src/components/views/HomeView.tsx` | `totalBalance`, `income`, `expense`, `currency` | منطبق با `EV-004` (حساب کل تومانی) |
| `CMP-002` | AccountsCarousel | `src/components/views/HomeView.tsx` | `accounts: AccountItem[]` | اسکرول افقی کارت‌های بانکی و نقدی |
| `CMP-003` | JalaliCalendarGrid | `src/components/views/TransactionsView.tsx` | `currentMonth`, `onSelectDate`, `activeDate` | شروع از شنبه در fa؛ برجیسنگی روزهای دارای تراکنش |
| `CMP-004` | CashflowChart | `src/components/views/ReportsView.tsx` | `period: '6m' | '12m'`, `transactions` | مقایسه ستونی درآمد/هزینه + جدول دسترس‌پذیر |
| `CMP-005` | NumericKeypad | `src/components/LockScreen.tsx` | `onDigit: (d: string) => void`, `onClear` | کلیدهای ۰ تا ۹ با افکت لرزش خطای پین |
| `CMP-006` | BottomNavigation | `src/components/BottomNav.tsx` | `activeTab`, `onTabChange` | ۴ تب اصلی (داشبورد، تراکنش‌ها، گزارش‌ها، تنظیمات) |

---

## ۵. ماتریس فرم‌ها و اعتبارسنجی ورودی‌ها (Forms & Validation Engine)

### ۵.۱ فرم ثبت تراکنش جدید (`FRM-001`)
* نوع تراکنش: هزینه، درآمد، انتقال، بدهی.
* مبلغ: ورودی عددی الزامی با اعتبارسنجی عدد صحیح مثبت بزرگتر از صفر (`BR-001`).
* حساب مبدأ: انتخاب اجباری حساب از میان حساب‌های فعال.
* دسته‌بندی: اجباری برای هزینه و درآمد (با انتخاب آیکون و رنگ).
* تاریخ: پیش‌فرض تاریخ جاری؛ پشتیبانی از تقویم شمسی جلالی در `fa-IR`.

### ۵.۲ فرم افزودن حساب بانکی / نقدی (`FRM-002`)
* نام حساب: رشته متنی غیرخالی (حداکثر ۵۰ کاراکتر).
* نوع حساب: بانک، کیف پول نقدی، کارت، سپرده، سرمایه‌گذاری.
* موجودی اولیه: عدد صحیح با مقدار پیش‌فرض صفر.

### ۵.۳ فرم ایجاد دسته‌بندی و اهداف (`FRM-003`)
* عنوان دسته: متنی با اعتبارسنجی عدم تکرار در والد مشترک.
* آیکون و رنگ: انتخاب از میان گرید ۳۴ تایی آیکون‌های SVG و پالت رنگی استاندارد.

---

## ۶. مشخصات رمزنگاری و پایداری کلاینت (Crypto & Storage Engine)

* **پایگاه داده کلاینت:** IndexedDB با نام `rizkharj` و نگارش ۷ (`meta.v = 7`).
* **فروشگاه‌های داده (Object Stores):**
  1. `meta`: پیکربندی عمومی، ارز پایه، نوع تقویم، وضعیت راه‌اندازی و پین.
  2. `accounts`: مشخصات و موجودی حساب‌های مالی.
  3. `categories`: دسته‌های هزینه و درآمد با شناسه آیکون.
  4. `transactions`: تاریخچه تراکنش‌ها با فیلدهای `amount`, `date`, `accId`, `catId`, `type`.
* **رمزنگاری بکاپ محلی (`DEC-002`):**
  - اشتقاق کلید: الگوریتم PBKDF2 با ۱۰۰٬۰۰۰ دور تکرار و هش SHA-256 بر اساس رمز عبور کاربر.
  - رمزنگاری متقارن: AES-GCM ۲۵۶ بیتی با بردار مقداردهی تصادفی (IV) ۱۲ بایتی.
  - پسوند فایل خروجی: `.rkz`.

