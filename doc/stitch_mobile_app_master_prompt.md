# 📱 سند جامع پرامپت اجرایی و مشخصات فنی برای ساخت اپلیکیشن موبایل در Google Stitch
## Master System Prompt & Technical SRS: 100% Native Mobile App «حساب کتاب» (HesabKetab)
### اپلیکیشن موبایل اختصاصی «حساب کتاب» با طراحی مدرن فین‌تک، اسپلش اسکرین خیره‌کننده، معماری ۱۰۰٪ Native Mobile و آفلاین

> 💡 **راهنمای استفاده:** این سند را به طور کامل به عنوان پرامپت ورودی (Master Prompt / PRD) در ابزار **Google Stitch** یا هر محیط هوش مصنوعی توسعه موبایل قرار دهید. کلیه ویژگی‌ها، منطق‌های محاسباتی، ساختار داده، اسپلش اسکرین و نیازمندی‌های بصری موبایل به صورت ۱۰۰٪ خودکفا (Self-Contained) تدوین شده است. این طرح **صرفاً و منحصراً برای فُرم‌فکتور موبایل (Mobile-Only)** طراحی شده و فاقد هرگونه چیدمان یا المان دسکتاپ است.

---

## 🎯 بخش ۱: دستورالعمل و نقش سیستم (System Prompt & Persona)

```text
شما یک Senior Mobile App Architect و UI/UX Designer تراز اول در حوزه فین‌تک موبایل (Mobile Fintech) هستید. وظیفه شما پیاده‌سازی یک اپلیکیشن موبایل اختصاصی (Pure Mobile App) فوق‌العاده جذاب، مدرن، روان و کامل مدیریت مالی شخصی به نام «حساب کتاب (HesabKetab)» است.

الزامات قطعی و غیرقابل مذاکره:
۱. معماری ۱۰۰٪ موبایل خالص (Strictly Mobile-Only): طراحی به هیچ عنوان نباید شامل چیدمان دسکتاپ، سایدبار چندستونه یا پنجره‌های وب باشد. همه چیز منحصراً بر پایه فُرم‌فکتور گوشی‌های همراه (iOS / Android) با ارگونومی شست دست (Thumb-Zone)، تب‌بار پایینی (Bottom Navigation) و کشوهای لغزنده از پایین (Native Bottom Sheets) استوار است.
۲. برابری ۱ به ۱ امکانات (Zero-Shortcut Rule): حفظ ۱۰۰٪ کلیه امکانات مالی، فرمول‌های ریاضی، مدل‌های داده و زیرسیستم‌های کشف‌شده در این سند بدون هیچ‌گونه خلاصه کردن، حذف فیلدها یا ایجاد صفحات ماک/تستی.
۳. طراحی بصری در کلاس جهانی (World-Class Fintech Aesthetic): الهام‌گرفته از استانداردهای برتر اپ‌های مالی دنیا (مانند Revolut, Apple Wallet, Cash App) با پالت‌های اختصاصی تاریک و روشن، خطوط نئونی زمردی ملایم، شیشه‌گرایی (Glassmorphism) و میکرو-انیمیشن‌های سیال ۶۰ فریم بر ثانیه.
۴. اسپلش اسکرین (Splash Screen) بسیار شیک و تاثیرگذار با انیمیشن روان برند «حساب کتاب».
۵. معماری کاملاً محلی و آفلاین (Local-First & Zero-Knowledge): بدون نیاز به ثبت‌نام یا سرور بک‌اند؛ کلیه تراکنش‌ها، مبالغ و تصاویر رسیدها در حافظه محلی گوشی ذخیره شده و بکاپ‌ها با استاندارد رمزنگاری AES-256-GCM محافظت می‌شوند.
۶. پشتیبانی بومی از زبان فارسی (RTL)، تقویم جلالی ۳۳ ساله و ۱۵۶ ارز جهانی با محوریت تومان (IRT).
```

---

## ✨ بخش ۲: اسپلش اسکرین خیره‌کننده موبایل (Mobile Splash Screen & Motion)

### ۱. کانسپت بصری اسپلش اسکرین (Visual Concept & Layout)
* **پس‌زمینه (Background):** مش گرادیان عمیق مشکی-سرمه‌ای ابسیدین (`#0A1118` تا `#0F1720`) همراه با هاله نوری ارگانیک محیطی (Radial Ambient Glow) به رنگ سبز زمردی فین‌تک (`rgba(63, 188, 153, 0.14)`) در مرکز صفحه نمایش گوشی.
* **نشان و لوگوی مرکزی (Brand Emblem):**
  * مونوگرام هندسی مدرن نماد «حساب کتاب» (ترکیب هنری حروف H و K یا ترازوی هندسی انتزاعی) با گرادیان سبز نعنایی متالیک به زمردی درخشان (`#3FBC99` به `#157F65`).
  * قاب شیشه‌ای مات ملایم کپسولی (Frosted Glass Container با `backdrop-filter: blur(20px)`) با حاشیه نورانی ۱ پیکسلی دور لوگو (`border: 1px solid rgba(255, 255, 255, 0.1)`).
* **تایپوگرافی برند (Typography):**
  * عنوان بزرگ و مقتدر **«حساب کتاب»** به فارسی با فونت وزیرمتن ضخیم (Vazirmatn Bold).
  * در زیر آن، عنوان لاتین با تایپوگرافی مدرن ژئومتریک: `HesabKetab`.
  * اسلوگان رسمی برند در زیر لوگو با فونت ملایم:
    > **«حساب کتاب، دقیق و بی‌دردسر»**
* **بخش فوتر امنیتی و شاخص لودینگ (Security Badge & Loader):**
  * در پایین صفحه بالای نوار هوم گوشی (Home Indicator)، نمایش یک نشان ظریف کپسولی شیشه‌ای با متن:
    `🔒 ۱۰۰٪ آفلاین و ذخیره فقط روی حافظه گوشی`
  * یک خط باریک لودینگ نئونی شیمر (Shimmer Progress Line) با حرکت سیال نور سبز که نشان‌دهنده آماده شدن سریع پایگاه داده محلی است.

### ۲. جدول زمانی موشن و انیمیشن اسپلش (Motion Choreography)
```text
[0.0s - 0.4s]: پس‌زمینه لود شده و هاله سبز با ملایمت در مرکز منبسط می‌شود (Fade-in & Scale 0.8 -> 1.0).
[0.3s - 0.8s]: مونوگرام «حساب کتاب» با انیمیشن فنری ملایم (Spring Ease-Out) وارد مرکز صفحه شده و پالس درخشش نوری می‌زند.
[0.6s - 1.0s]: عناوین «حساب کتاب» و «HesabKetab» به همراه اسلوگان به صورت پلکانی با شفافیت ظاهر می‌شوند.
[1.2s - 1.5s]: محو شدن نرم اسپلش (Cross-Dissolve Fade) و انتقال سریع به صفحه قفل بیومتریک/پین (در صورت فعال بودن) یا داشبورد اصلی.
```

### ۳. پرامپت مستقل تولید گرافیک و موکاپ اسپلش در هوش مصنوعی (AI Image Prompt):
```text
"Ultra-luxurious mobile app splash screen interface for a modern personal finance fintech app named 'حساب کتاب' (HesabKetab). High-end dark mode mobile UI, deep obsidian navy background (#0F1720) with a subtle radial emerald-mint ambient glow. In the center, an elegant modern geometric fintech monogram emblem in glowing satin mint green (#3FBC99) with frosted glassmorphism accents. Below the emblem, bold clean typography reading 'حساب کتاب' and Latin subtitle 'HesabKetab' with tagline 'دقیق و بی‌دردسر'. At the bottom, a delicate frosted pill badge displaying a subtle lock icon with Persian micro-text and a minimal glowing accent progress line. 8k resolution, minimalist luxury aesthetic, Apple HIG mobile design, high-end Dribbble showcase style, vertical smartphone screen, no desktop bezel."
```

---

## 🎨 بخش ۳: دیزاین سیستم موبایل و توکن‌های بصری (Mobile Design System)

### ۱. پالت رنگی اختصاصی موبایل (Fintech Dark & Light Palettes)

```css
/* تم تاریک پیش‌فرض موبایل (Fintech Deep Obsidian) */
:root[data-theme="dark"] {
  --bg-primary: #0F1720;          /* پس‌زمینه اصلی گوشی */
  --bg-surface: #182330;          /* کارت‌های داشبورد و شیت‌ها */
  --bg-surface-elevated: #22303F; /* اینپوت‌ها و فیلدهای ورودی لمسی */
  --bg-surface-border: #263444;   /* خطوط جداکننده و بردرها */
  
  --ink-primary: #EEF2F6;         /* عناوین، ارقام و مبالغ کلیدی */
  --ink-secondary: #A9B4C0;       /* لیبل‌ها و توضیحات راهنما */
  --ink-tertiary: #7B8794;        /* پلیس‌هولدرها و متون فرعی */
  
  --accent-primary: #3FBC99;      /* سبز نعنایی لوکس فین‌تک (رنگ کلیدی) */
  --accent-soft: #163B33;         /* پس‌زمینه چیپ‌ها و دکمه‌های فعال */
  --accent-ink: #0B1A15;          /* متن روی دکمه‌های اکسنت */
  
  --income: #3FBC99;              /* رنگ درآمد و شاخص‌های مثبت (سبز) */
  --expense: #FF7B51;             /* رنگ هزینه و مبالغ منفی (مرجانی گرم) */
  --warning: #E0B94A;             /* هشدار بودجه و سررسیدها (طلایی) */
  --danger: #FF5252;              /* عملیات حذف و خطاهای حیاتی (قرمز) */
}

/* تم روشن متناظر موبایل (Sleek Modern Light) */
:root[data-theme="light"] {
  --bg-primary: #F3F5F8;
  --bg-surface: #FFFFFF;
  --bg-surface-elevated: #EBEFF4;
  --bg-surface-border: #E2E7ED;
  
  --ink-primary: #1B2635;
  --ink-secondary: #5C6875;
  --ink-tertiary: #7E8995;
  
  --accent-primary: #157F65;
  --accent-soft: #DDF2EA;
  --accent-ink: #FFFFFF;
  
  --income: #2A9D82;
  --expense: #F0603B;
  --warning: #8F6207;
  --danger: #D32F2F;
}
```

### ۲. پالت رنگ‌های موجودیت‌ها (Category & Account Color Slots)
۹ رنگ هماهنگ برای حساب‌ها، دسته‌ها، دارایی‌ها و اهداف:
1. آبی سرمایه‌گذاری: `#2A78D6`
2. نارنجی خرید: `#EB6834`
3. سبز خوراک: `#1BAF7A`
4. طلایی پس‌انداز: `#EDA100`
5. صورتی سرگرمی: `#E87BA4`
6. سبز یشمی پول نقد: `#008300`
7. بنفش آموزش: `#4A3AA7`
8. قرمز سلامت: `#E34948`
9. خاکستری فیلی عمومی: `#8A9793`

### ۳. تایپوگرافی، ارگونومی و اصول تعامل لمسی موبایل (Mobile Ergonomics)
* **فونت اصلی فارسی:** `Vazirmatn` (وزن‌های ۴۰۰، ۵۰۰، ۶۰۰، ۷۰۰، ۸۰۰) با ارقام یکپارچه جدولی (`tabular-nums`).
* **ارگونومی شست دست (Thumb-Zone Optimization):** تمامی اکشن‌های پرتکرار (دکمه ثبت تراکنش، انتخابگر تاریخ، سوییچ بین تب‌ها، دکمه‌های تایید فرم) در نیمه پایینی صفحه موبایل قرار دارند تا به راحتی با شست یک دست قابل استفاده باشند.
* **کشوهای لغزنده (Swipeable Bottom Sheets):** هیچ پنجره مدال معلق یا پاپ‌آپ مزاحمی وجود ندارد. کلیه فرم‌ها و تنظیمات از لبه پایین صفحه بالا آمده و دارای دستگیره لغزش (`Drag Handle`) جهت بستن سریع با سوایپ به پایین هستند.
* **فیدبک لمسی (Haptic Feedback):** لرزش ظریف ویبره گوشی در هنگام ثبت تراکنش، لمس کلیدهای پد عددی، و تغییر وضعیت سوییچ‌ها.
* **شعاع انحنای گوشه‌ها (Border Radius):**
  * کارت‌های داشبورد موبایل: `22px`
  * گوشه‌های بالایی Bottom Sheetها: `28px`
  * فیلدهای ورودی لمسی: `14px`
  * دکمه‌های کپسولی (Pills): `9999px`

---

## 🏗️ بخش ۴: مدل‌های داده کامل (TypeScript Data Schemas)

```typescript
// وضعیت کامل پایگاه داده محلی اپلیکیشن حساب کتاب (Local Database V7)
export interface HesabKetabDatabase {
  meta: {
    v: 7;                           // نسخه اسکیمای داده
    firstUse: number;               // تایم‌استمپ میلی‌ثانیه اولین ورود
    updatedAt: number;              // تایم‌استمپ میلی‌ثانیه آخرین تغییر
    onboarded: boolean;             // وضعیت تکمیل فرآیند آنبوردینگ
    tourDone: boolean;
    lastBackup: number;
    budgetHist: Record<string, Record<string, number>>; // تاریخچه تغییرات بودجه (catId یا _m -> ISO date -> مبلغ)
    members?: { id: string; name: string; color?: number }[]; // حالت اشتراکی خانواده
    settings: {
      lang: 'fa' | 'en' | 'de';
      currency: string;             // ارز پیش‌فرض: 'IRT' (تومان)
      calendar: 'jalali' | 'gregorian';
      budget: number;               // بودجه کل ماهانه
      weeklyBudget: number;         // بودجه هفتگی
      rates: Record<string, number>;// نرخ ارزها نسبت به ارز پایه
      pin: string;                  // پین کد ۴ رقمی امنیتی
      backupReminder: 'weekly' | 'monthly' | 'off';
      theme: 'system' | 'light' | 'dark';
      accent: 'teal' | 'blue' | 'purple' | 'orange' | 'rose';
      faLayout: 'rtl' | 'fixed';
      me?: string;
    };
    categories: CategoryItem[];
    accounts: AccountItem[];
    budgets: Record<string, number>; // سقف بودجه ماهانه هر دسته
    recurring: RecurringRule[];
    people: PersonItem[];
    goals: SavingsGoal[];
    assets: AssetItem[];
    loans: LoanItem[];
  };
  tx: Record<string, { updatedAt: number; items: TransactionItem[] }>; // کلید: نام ماه مانند "1403-08"
}

// مدل تراکنش مالی
export interface TransactionItem {
  id: string;                       // 'tx_' + uuid
  type: 'expense' | 'income' | 'transfer' | 'debt';
  amount: number;                   // مبلغ به ارز حساب مبدا
  date: string;                     // YYYY-MM-DD
  note: string;
  accId: string;                    // حساب مبدأ
  catId?: string;                   // شناسه دسته (برای هزینه/درآمد)
  sub?: string;                     // زیردسته یا نوع قرض ('lent' | 'borrowed' | 'received' | 'paid')
  toId?: string;                    // حساب مقصد (در انتقال)
  toAmount?: number;                // مبلغ دریافتی حساب مقصد
  personId?: string;                // شخص طرف حساب (در قرض/بدهی)
  baseAmt?: number;                 // معادل ارز اصلی
  recId?: string;                   // شناسه قانون تکرار در صورت وجود
  attId?: string;                   // شناسه عکس رسید در IndexedDB
  split?: { catId: string; sub?: string; amount: number; note?: string }[];
  tags?: string[];
  shared?: boolean;                 // آیا هزینه اشتراکی خانواده است؟
  by?: string;                      // کدام عضو خانواده پرداخت کرده؟
}

// مدل حساب مالی
export interface AccountItem {
  id: string;                       // 'a_' + uuid
  name: string;
  type: 'bank' | 'cash' | 'card' | 'savings' | 'invest';
  initial: number;                  // موجودی اولیه
  currency: string;                 // پیش‌فرض: 'IRT'
  noTotal?: boolean;                // آیا از جمع موجودی کل استثنا شود؟
  color: number;                    // اندیس رنگ ۰ تا ۸
  icon?: string;
}

// مدل دسته‌بندی
export interface CategoryItem {
  id: string;
  name?: string;
  fa: string;
  en: string;
  de: string;
  type?: 'expense' | 'income';
  parent?: string;                  // شناسه دسته والد در زیردسته‌ها
  icon: string;                     // نام گلیف آیکون Lucide
  color: number;
}

// مدل طرف حساب بدهی/طلب
export interface PersonItem {
  id: string;                       // 'p_' + uuid
  name: string;
  initial: number;                  // مانده اولیه (مثبت: طلبکارید، منفی: بدهکارید)
  initialCur?: string;
}

// مدل دارایی‌های باارزش
export interface AssetItem {
  id: string;                       // 'ast_' + uuid
  name: string;                     // مثال: 'طلای ۱۸ عیار' یا 'سکه بهار آزادی'
  qty: number;                      // مقدار
  unit: 'g' | 'mesghal' | 'coin' | 'oz' | 'sqm' | 'pc' | 'custom';
  unitName?: string;
  price: number;                    // ارزش هر واحد
  cur: string;                      // واحد پول ارزش‌گذاری (مثال: IRT)
  color: number;
}

// مدل هدف پس‌انداز
export interface SavingsGoal {
  id: string;                       // 'g_' + uuid
  name: string;
  target: number;                   // مبلغ کل هدف
  saved: number;                    // پس‌انداز خارج از حساب‌های برنامه
  deadline?: string;                // تاریخ سررسید YYYY-MM-DD
  icon: string;
  color: number;
}

// مدل وام و تسهیلات
export interface LoanItem {
  id: string;                       // 'ln_' + uuid
  name: string;                     // مثال: 'وام مسکن'
  principal: number;                // اصل مبلغ وام (P)
  payment: number;                  // مبلغ هر قسط ماهانه (A)
  months: number;                   // تعداد کل اقساط (n)
  paid: number;                     // اقساط پرداخت‌شده تاکنون
  next: string;                     // تاریخ سررسید قسط بعدی
  accId?: string;                   // حسابی که قسط از آن پرداخت می‌شود
  makeRule: boolean;                // تبدیل به قانون تکراری خودکار
}

// مدل قوانین تکرار و قبوض
export interface RecurringRule {
  id: string;                       // 'rec_' + uuid
  type: 'expense' | 'income' | 'transfer';
  amount: number;
  catId?: string;
  accId: string;
  toId?: string;
  freq: 'weekly' | 'n_weeks' | 'monthly' | 'n_months' | 'yearly';
  interval?: number;
  day: number;                      // روز سررسید
  leadDays: 0 | 1 | 3;              // یادآوری چند روز قبل
  confirmBefore: boolean;           // نیاز به تایید قبل از ثبت
  paused: boolean;
  last: string;
}
```

---

## 🧮 بخش ۵: فرمول‌ها و موتورهای محاسباتی مالی (Financial Engines)

### ۱. محاسبه نرخ سود واقعی وام (Implied Loan APR) با روش تنصیف عددی (Bisection Method)
نرخ سود واقعی وام‌های بانکی از معادله ارزش فعلی اقساط مساوی ($A = \frac{P \cdot r}{1 - (1 + r)^{-n}}$) از طریق تنصیف عددی در ۸۰ تکرار حل می‌شود:

```typescript
export function computeLoanAPR(principal: number, payment: number, months: number): number {
  const P = principal;
  const A = payment;
  const n = months;
  if (P <= 0 || A <= 0 || n <= 0 || A * n <= P * 1.0001) return 0;

  let lo = 0.0;
  let hi = 0.25; // حداکثر فرض نرخ سود ماهانه ۲۵٪
  for (let i = 0; i < 80; i++) {
    const mid = (lo + hi) / 2;
    const calcPay = (P * mid) / (1 - Math.pow(1 + mid, -n));
    if (calcPay > A) hi = mid;
    else lo = mid;
  }
  const monthlyRate = (lo + hi) / 2;
  return monthlyRate * 12; // نرخ سود سالانه
}
```

### ۲. شبیه‌ساز رهایی از بدهی (Debt Payoff Planner)
امکان انتخاب ۲ استراتژی معروف:
* **استراتژی گلوله برفی (Snowball):** اولویت با بدهی‌های دارای کمترین مانده؛ ایجاد انگیزه روانی سریع با تسویه خرده‌بدهی‌ها.
* **استراتژی بهمن (Avalanche):** اولویت با بدهی‌های دارای بالاترین نرخ سود؛ پرداخت کمترین سود در کل دوره.
* *مکانیزم آزادسازی اقساط:* با تسویه هر وام/قرض، مبلغ قسط آن بدهی به طور خودکار به بودجه مازاد ماه بعد برای بدهی‌های باقی‌مانده افزوده می‌شود.

### ۳. الگوریتم پیش‌بینی مخارج پایان ماه (Forecast Engine)
```typescript
export function calculateMonthForecast(spent: number, fixedBillsPaid: number, upcomingBills: number, daysPassed: number, totalDays: number) {
  const daysLeft = Math.max(0, totalDays - daysPassed);
  const dailyVariable = daysPassed > 0 ? Math.max(0, spent - fixedBillsPaid) / daysPassed : 0;
  const projectedTotal = spent + upcomingBills + (dailyVariable * daysLeft);
  return { dailyVariable, projectedTotal };
}
```

### ۴. موتور تقویم جلالی ۳۳ ساله (Jalali Leap Year Algorithm)
محاسبه دقیق سال کبیسه و تعداد روزهای هر ماه شمسی بدون اتکا به کتابخانه‌های خارجی:
```typescript
export function isLeapJalaliYear(jy: number): boolean {
  return (((((jy - ((jy > 0) ? 474 : 473)) % 2820) + 474) + 38) * 682) % 2816 < 682;
}

export function getJalaliMonthLength(jy: number, jm: number): number {
  if (jm <= 6) return 31;
  if (jm <= 11) return 30;
  return isLeapJalaliYear(jy) ? 30 : 29;
}
```

### ۵. نرخ برابری ثابت ریال و تومان
* رابطه ریاضی $1 \text{ Toman (IRT)} = 10 \text{ Rials (IRR)}$ به صورت ثابت قطعی پیاده‌سازی شده و از هیچ API خارجی برای آن استعلام نمی‌شود.

---

## 📱 بخش ۶: معماری صفحات، فرم‌ها و تجربه کاربری موبایل (Mobile Screens & Flows)

```mermaid
graph TD
    Splash["صفحه اسپلش اسکرین (Splash Screen)"] --> OnboardCheck{"آیا اولین ورود است؟"}
    OnboardCheck -- بله --> Onboarding["آنبوردینگ موبایل (زبان، ارز، تقویم)"]
    OnboardCheck -- خیر --> LockCheck{"آیا PIN فعال است؟"}
    Onboarding --> MainNav
    LockCheck -- بله --> LockScreen["پرده امنیتی و صفحه پین (PIN Lock)"]
    LockCheck -- خیر --> MainNav["ناوبری ۴ تب اصلی موبایل (Bottom Tab Bar)"]
    LockScreen --> MainNav
    
    subgraph Tabs [۴ تب اصلی در پایین صفحه موبایل]
        MainNav --> TabHome["🏠 خانه (Dashboard)"]
        MainNav --> TabTx["📄 تراکنش‌ها (Transactions & Calendar)"]
        MainNav --> TabReports["📊 گزارش و نمودارها (Analytics)"]
        MainNav --> TabSettings["⚙️ تنظیمات (Settings)"]
    end
    
    subgraph BottomSheets [فرم‌ها به صورت کشوی لغزنده از پایین با Drag Handle]
        TabHome -. دکمه شناور مرکزی + .-> SheetTx["ثبت تراکنش جدید (New Transaction)"]
        TabHome -. افزودن حساب .-> SheetAcc["حساب جدید (New Account)"]
        TabHome -. افزودن شخص .-> SheetPerson["شخص جدید (New Person)"]
        TabHome -. افزودن دارایی .-> SheetAsset["دارایی جدید (New Asset)"]
        TabHome -. افزودن هدف .-> SheetGoal["هدف پس‌انداز (New Goal)"]
        TabSettings -. وام‌ها .-> SheetLoan["وام و اقساط (Loans & APR)"]
        TabSettings -. تسویه بدهی .-> SheetDebtPlan["برنامه‌ریزی بدهی (Debt Plan)"]
        TabSettings -. قبوض .-> SheetBills["قبوض و اشتراک‌ها (Bills Calendar)"]
        TabSettings -. دفاتر مالی .-> SheetBooks["مدیریت دفاتر چندگانه (Multi-Book)"]
    end
```

### صفحه ۰: اسپلش اسکرین خیره‌کننده (Splash Screen)
* انیمیشن لودینگ ۱.۲ ثانیه‌ای مونوگرام «حساب کتاب» با پالس نورانی زمردی و ترنزیشن محو شونده نرم.
* آماده‌سازی دیتابیس محلی در بک‌گراند بدون اتلاف وقت کاربر.
* در اولین ورود: هدایت به صفحه ۱ (آنبوردینگ)؛ در دفعات بعدی: هدایت به صفحه قفل بیومتریک/پین یا داشبورد اصلی.

### صفحه ۱: آنبوردینگ موبایل (Mobile Onboarding Flow)
* کارت مینیمال با لوگوی زمردی «حساب کتاب».
* کنترل ۳ حالته انتخاب زبان (`فارسی`, `Deutsch`, `English`).
* کنترل ۲ حالته تقویم (`شمسی`, `میلادی`).
* انتخاب واحد پول اصلی (پیش‌فرض: `تومان - IRT`).
* دکمه بزرگ سبز نعنایی `شروع` با زیرنویس اطمینان‌بخش: *«داده‌ها فقط روی همین دستگاه می‌ماند؛ بدون حساب کاربری.»*

### صفحه ۲: پرده امنیتی پین‌کد و بیومتریک (Mobile PIN & Biometrics)
* ۴ دایره مینیمال که با تایپ هر رقم روشن می‌شوند.
* پد عددی لمسی اختصاصی با دکمه‌های بزرگ ارگونومیک، کلید Backspace و کلید احراز هویت بیومتریک (Face ID / اثر انگشت).
* انیمیشن لرزش کارت در صورت ورود اشتباه پین همراه با فیدبک لمسی Haptic Error.

### صفحه ۳: تب خانه موبایل (Mobile Home Dashboard)
* **هدر موبایل:** عنوان **«حساب کتاب»** در سمت راست، تاریخ روز به شمسی (مثال: `دوشنبه ۴ آبان`) و آیکون دفتر فعال در سمت چپ.
* **کارت موجودی کل (Net Liquid Balance):** نمایش رقم کل دارایی مایع به تومان با فونت درشت، همراه با دکمه چشم (`👁`) برای مخفی/نمایان کردن رقم با انیمیشن تار شونده ملایم.
* **اسکرول افقی کارت‌های حساب (Accounts Carousel):** کارت‌های لمسی حساب بانکی، پول نقد، کارت اعتباری، سرمایه‌گذاری و دکمه `+ حساب جدید`.
* **انتخابگر ماه (Month Picker Strip):** نوار افقی روان جابه‌جایی ماه (`< آبان ۱۴۰۵ (این ماه) >`).
* **کارت‌های دخل و خرج:** دو باکس مجزای افقی با دات سبز و قرمز برای مقایسه مجموع درآمد و هزینه ماه جاری.
* **ویجت هوشمند سقف بودجه:** نوار پیشرفت حلقه‌ای با هشدار تغییر رنگ در صورت نزدیک شدن به سقف بودجه.
* **ویجت‌های تعاملی داشبورد:**
  * بخش بدهی و طلب (مجموع مبالغ طلب و بدهی از افراد).
  * بخش دارایی‌های ارزشمند (طلا، سکه، ارز، مسکن با ارزش روز).
  * بخش اهداف پس‌انداز (نوارهای پیشرفت پس‌انداز تا خرید هدف).
  * بخش آخرین تراکنش‌ها با آیکون‌های وکتور شاخص.
* **دکمه اکشن شناور مرکزی (Floating Action Button):** دکمه دایره‌ای بزرگ برجسته `+` در مرکز تب‌بار پایین برای ثبت فوری تراکنش.

### صفحه ۴: کشوی ثبت تراکنش جدید (New Transaction Bottom Sheet)
* باز شدن با انیمیشن نرم کشویی از پایین صفحه (Bottom Sheet) دارای دکمه بستن و دستگیره لغزش (Drag Handle).
* تب ۴ حالته ارگونومیک: `[ هزینه | درآمد | انتقال | قرض ]`.
* فیلد ورود مبلغ با ارقام درشت، کلید تغییر ارز و پد عددی لمسی.
* **در هزینه:** انتخاب حساب پرداخت، شبکه دسته‌بندی‌ها با ۳۴۴ آیکون دسته‌بندی، چیپ‌های تاریخ سریع (`دیروز | امروز`)، دکمه تقسیم هزینه (`Split`) بین چند دسته، ضمیمه عکس رسید (`IndexedDB`)، و کلید تکرار دوره‌ای.
* **در انتقال:** انتخاب حساب مبدأ (`از`) و مقصد (`به`) با امکان تسعیر ارز.
* **در قرض:** ماتریس ۴ حالته (`قرض دادم | قرض گرفتم | پس دادم | پس گرفتم`) و انتخاب شخص.

### صفحه ۵: تب تراکنش‌ها و تقویم ماهانه (Transactions & Jalali Calendar)
* فیلد جستجوی زنده در نام تراکنش‌ها، دسته‌ها و یادداشت‌ها.
* چیپ‌های افقی فیلتر: `همه`, `هزینه`, `درآمد`, `انتقال`, `قرض`.
* سوییچ دوحالته: `[ تقویم | فهرست ]`.
* **تقویم ماهانه شمسی:** ماتریس ۷ ستونه ایام هفته (`ش, ی, د, س, چ, پ, ج`) با مستطیل‌های نرم، هایلایت روز جاری، دات‌های نشانگر تراکنش و فیلتر شدن تراکنش‌های هر روز با تپ روی آن خانه تقویم.

### صفحه ۶: تب گزارش‌ها و تحلیل‌های مالی (Reports & Analytics)
* انتخاب بازه زمانی (`۶ ماه اخیر`, `۱۲ ماه اخیر`, `بازه دلخواه`).
* ۴ کارت شاخص کلیدی KPI (میانگین هزینه ماه، میانگین درآمد، بیشترین خرج، درصد نرخ پس‌انداز).
* نمودار میله‌ای مقایسه‌ای هزینه‌ها و درآمدها در ماه‌های متوالی.
* نمودار دونات سهم دسته‌ها از کل مخارج با درصد و مبالغ.
* کارت پیش‌بینی مخارج تا پایان ماه بر اساس میانگین مخارج روزمره.
* دکمه تولید فایل خروجی PDF و گزارش متنی CSV جهت اشتراک‌گذاری در پیام‌رسان‌های موبایل.

### صفحه ۷: تب تنظیمات و مدیریت دفاتر (Settings)
* کارت عمومی: زبان، ظاهر (تاریک/روشن/خودکار)، رنگ اکسنت اصلی، تقویم و واحد پول.
* کارت ماژول‌ها: مدیریت حساب‌ها و بودجه‌ها، دسته‌بندی‌ها، افراد و بدهی‌ها، اهداف، وام‌ها و قبوض دوره‌ای.
* کارت دفاتر مالی (Multi-Book): امکان ایجاد و سوییچ بین دفاتر مجزا (مثلاً: شخصی، کاری، مسافرت).
* کارت امنیت: تنظیم یا تغییر پین ۴ رقمی، فعال‌سازی بیومتریک، تنظیم زمان قفل خودکار.
* کارت پشتیبان‌گیری: خروجی فایل رمزنگاری‌شده با الگوریتم `AES-256-GCM` و مشتق‌سازی `PBKDF2` (با ۱۵۰,۰۰۰ دور تکرار).

---

## 🔒 بخش ۷: امنیت، رمزنگاری و پایداری داده (Security & Offline Engine)

1. **کلید اصلی پایگاه داده محلی:** `hesabketab.v1` (با پشتیبانی از بازیابی کلیدهای قبلی) در حافظه محلی گوشی.
2. **کلید نسخه پشتیبان اضطراری:** `hesabketab.v1.bak` قبل از اعمال هر تغییر حساس.
3. **پایگاه داده رسیدها:** IndexedDB با نام `hesabketab` و مخزن `receipts` (تصاویر JPEG با ابعاد حداکثر ۱۲۸۰px و کیفیت 0.7).
4. **مشخصات فنی رمزنگاری بکاپ:**
```typescript
const CRYPTO_SPEC = {
  app: 'hesabketab',
  algorithm: 'AES-GCM',
  keyLength: 256,
  ivLength: 12, // 12 bytes random IV
  kdf: 'PBKDF2',
  hash: 'SHA-256',
  iterations: 150000,
  saltLength: 16 // 16 bytes random salt
};
```

---

## ✅ بخش ۸: چک‌لیست تضمین کیفیت برای Google Stitch (Anti-Shortcut Checklist)

هنگام کامپایل و تولید اپلیکیشن، مدل هوش مصنوعی موظف است موارد زیر را اعتبارسنجی کند:
- [ ] طراحی ۱۰۰٪ مخصوص موبایل باشد و هیچ‌گونه چیدمان یا سایدبار دسکتاپ تولید نشود.
- [ ] نام اپلیکیشن در تمامی هدرها، اسپلش، متادیتا و فایل‌های خروجی منحصراً «حساب کتاب» (HesabKetab) باشد.
- [ ] اسپلش اسکرین روان با هاله نئونی ملایم زمردی و ترنزیشن محو شونده پیاده‌سازی شود.
- [ ] هیچ صفحه‌ای فاقد استیت‌های خالی (Empty States) جذاب با آیکون‌های وکتور نباشد.
- [ ] محاسبه سود وام‌ها دقیقاً بر اساس معادله تنصیف عددی ۸۰ تکراره انجام شود.
- [ ] در تراکنش‌های قرضی، اثر ثبت «قرض دادم» بر افزایش طلب و «پس گرفتم» بر تسویه شخص به طور خودکار اعمال گردد.
- [ ] مبالغ عددی در سراسر اپ با اعداد فارسی و با جداکننده سه رقم سه رقم (`۳,۸۰۰,۰۰۰ تومان`) فرمت شوند.
- [ ] فیلدهای ورودی دارای اعتبارسنجی ارقام نامعتبر یا مقادیر منفی غیرمجاز باشند.
- [ ] اپلیکیشن بدون اینترنت ۱۰۰٪ پایدار بوده و کلیه امکانات بدون سرور خارجی کار کنند.
