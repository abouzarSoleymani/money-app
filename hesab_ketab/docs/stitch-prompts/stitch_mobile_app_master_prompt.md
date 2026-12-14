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

## ✨ بخش ۲: اسپلش اسکرین خیره‌کننده موبایل (Mobile Splash Screen & Motion: Coin in a Swaying Bubble)

### ۱. کانسپت بصری اسپلش اسکرین (Visual Concept & Layout)
* **پس‌زمینه (Background):**
  * **تم تاریک (Dark Mode):** پس‌زمینه ابسیدین فوق‌العاده مینیمال و لوکس (`#0A1118` تا `#0F1720`) همراه با یک هاله نوری ارگانیک بسیار ملایم در مرکز (Radial Ambient Glow) با ته‌رنگ طلایی و سبز فین‌تک (`rgba(224, 185, 74, 0.08)` و `rgba(63, 188, 153, 0.06)`).
  * **تم روشن (Light Mode):** بوم بسیار تمیز، ملایم و لوکس بژ-سفید ابریشمی (`#F8FAFC` تا `#EDF2F7`) با هاله ملایم عاجی-طلایی.
* **المان مرکزی - سکه طلایی در حباب شیشه‌ای معلق (Coin Inside a Translucent Glass Bubble):**
  * **حباب کریستالی ترنسپرنت (Glassmorphism Bubble Orb):**
    * حباب کروی شیشه‌ای براق با قطری در حدود ۱۴۰ پیکسل.
    * حاشیه باریک نورانی رنگین‌کمانی و بازتاب نور اسپکولار هلالی (Curved Specular Glare Arc) در بالا-چپ حباب که عمق سه‌بعدی شیشه را تداعی می‌کند.
    * بازتاب نرم لبه‌ای (Fresnel Rim Highlight) و شکست نور ملایم کریستالی.
  * **سکه طلایی سه‌بعدی لوکس (3D Embossed Golden Bullion Coin):**
    * مستقر دقیقاً در مرکز ثقل داخل حباب شناور با ابعاد حدود ۷۴ پیکسل.
    * لبه‌های دندانه‌دار و شیاردار متالیک با رینگ برجسته، گرادیان طلای ۲۴ عیار براق (`#FFE082` -> `#FFB300` -> `#B78103`).
    * نقش برجسته نماد مدرن فین‌تک و حرف اختصاری در مرکز سکه با خطوط شاین براق ۴۵ درجه.
* **حرکت و انیمیشن شناوری (Harmonic Swaying Motion):**
  * حباب حاوی سکه به صورت یک پاندول ملایم و شناور مایع، با یک حرکت هارمونیک فوق‌العاده نرم و سینوسی (Sine Wave) به آرامی به سمت **چپ و راست (Left to Right Swaying)** تاب می‌خورد (`translate(-22px to +22px)`).
  * همراه با چرخش زاویه‌ای بسیار ظریف (Tilt Rotation) حدود ±۴.۵ درجه همگام با جهت تاب خوردن، و حرکت عمودی شناوری نامحسوس (Floating Bobbing) که حس غوطه‌وری بی‌وزن در فضا را القا می‌کند.
* **تایپوگرافی برند (Brand Typography):**
  * عنوان بزرگ و مقتدر **«حساب کتاب»** به فارسی با فونت مدرن و ضخیم، با کنتراست عالی.
  * زیرعنوان دقیق: **«مدیریت هوشمند، دقیق و امن امور مالی»**.
* **بخش فوتر امنیتی و شاخص لودینگ (Security Badge & Loader):**
  * در پایین صفحه بالای نوار هوم گوشی (Home Indicator)، نمایش نشان کپسولی شیشه‌ای ظریف با متن:
    `🔒 ۱۰۰٪ آفلاین و امن • بدون نیاز به سرور`
  * خط باریک پیشرفت لودینگ نئونی با حرکت آرام شیمر (Shimmer Progress Line).

### ۲. پرامپت اختصاصی نسخه دارک مود در Google Stitch (Dark Mode Master Prompt):
```text
Title: HesabKetab Splash Screen - Coin in Swaying Bubble (Dark Mode)
Screen Dimensions: 390x844 (Native Mobile iPhone 16 Pro / Pixel 9 form factor, vertical, thumb-zone ergonomics, no desktop bezels)
Background: Deep cosmic obsidian gradient (#070B12 to #0F1725 to #090E18) with a soft radial ambient warmth in the center (#E0B94A at 12% opacity, #3FBC99 at 8% opacity). Tiny drifting ambient light flecks floating subtly upward in the background.

Hero Central Visual:
- Weightless crystal glass orb bubble (diameter: 144px) floating dead-center.
- Photorealistic glassmorphism: subtle chromatic rainbow aberration on the rim, brilliant white curved specular glare arc (opacity 0.95) on the top-left, and delicate rim bounce reflection on the bottom-right.
- Under the bubble, a responsive soft glass shadow (#000000 at 40% blur 24px) that moves smoothly with the swaying physics.
- Suspended inside the bubble, a minted 24K gold bullion coin (diameter: 74px) with reeded milled edges (36 micro-notches), rich metallic gold gradient (#FFF7D6 to #FFD54F to #FFB300 to #8F5300), and an embossed Persian monogram "ح‌ک" with deep 3D bevels and drop shadows.

Motion & Animation Physics:
- Continuous, buttery-smooth 60fps harmonic swaying: The glass bubble sways horizontally left-to-right (translateX: -22px to +22px, rotation: -4.5deg to +4.5deg, cycle: 2.8s ease-in-out infinite).
- Liquid secondary inertia: The golden coin inside lags slightly behind the bubble's sway with a 0.15s phase shift, simulating authentic suspension in a fluid or zero-G field.
- Dynamic specular light sweep across the golden coin face that shifts reactively as the coin tilts.

Branding & Typography (Below the Orb):
- Title: "حساب کتاب" in heavy, high-contrast typography (#FFFFFF with subtle deep drop shadow).
- Subtitle: "مدیریت هوشمند، دقیق و امن امور مالی" in elegant muted slate (#94A3B8).

Footer Elements:
- Frosted glass security capsule badge: "🔒 ۱۰۰٪ آفلاین و محرمانه • معماری بدون سرور" with an emerald glowing dot (#3FBC99).
- Minimalist circular loading indicator in mint emerald.
```

### ۳. پرامپت اختصاصی نسخه لایت مود در Google Stitch (Light Mode Master Prompt):
```text
Title: HesabKetab Splash Screen - Coin in Swaying Bubble (Light Mode)
Screen Dimensions: 390x844 (Native Mobile iPhone 16 Pro / Pixel 9 form factor, vertical, thumb-zone ergonomics, no desktop bezels)
Background: Pristine pearlescent silk porcelain canvas (#FAFBFD to #F1F5F9 to #E8EEF5) with a serene champagne-gold radial ambient glow in the center (#F59E0B at 14% opacity, #0D9488 at 7% opacity).

Hero Central Visual:
- Luminous crystal glass bubble orb (diameter: 144px) with ultra-clean transparency.
- Crystal refraction styling: high-contrast curved white specular highlight arc on the top-left, thin pearlescent border (#FFFFFF at 80% opacity), soft teal/gold inner caustics, and a warm frosted glass shadow beneath with caustic light patterns.
- Floating in the center of the bubble, a brilliant minted 24K gold bullion medallion (diameter: 74px) with crisp metallic milled ridges, polished gold bevels (#FFF9C4 to #FFB300 to #C67C00), and an embossed Persian monogram "ح‌ک" with rich 3D shading.

Motion & Animation Physics:
- Continuous, silky 60fps harmonic swaying: The bubble glides smoothly left to right (translateX: -22px to +22px, rotation: -4.5deg to +4.5deg, cycle: 2.8s ease-in-out infinite).
- Organic secondary inertia: The gold coin floats with subtle fluid inertia, lagging slightly behind the bubble for ultra-realistic physical suspension.
- Dynamic light reflection that glides across the polished coin as it tilts.

Branding & Typography (Below the Orb):
- Title: "حساب کتاب" in deep, authoritative luxury navy (#0F172A, font-weight: 900).
- Subtitle: "مدیریت هوشمند، دقیق و امن امور مالی" in refined slate (#475569).

Footer Elements:
- White frosted glass capsule pill with subtle light border (#E2E8F0) and soft shadow: "🔒 ۱۰۰٪ آفلاین و محرمانه • معماری بدون سرور" with an emerald status dot.
- Minimalist circular loading spinner in deep teal emerald (#0D9488).
```

### ۴. کدهای انیمیشن و موشن CSS برای پیش‌نمایش در Stitch:
```css
@keyframes bubbleSway {
  0%, 100% { transform: translate(-22px, 0px) rotate(-4.5deg); }
  50% { transform: translate(22px, -6px) rotate(4.5deg); }
}

@keyframes coinInertia {
  0%, 100% { transform: translate(-17px, -2px) rotate(-5.5deg); }
  50% { transform: translate(17px, -4px) rotate(5.5deg); }
}

@keyframes auraPulse {
  0%, 100% { transform: scale(0.95); opacity: 0.8; }
  50% { transform: scale(1.05); opacity: 1.0; }
}

.bubble-hero {
  animation: bubbleSway 2.8s ease-in-out infinite alternate;
}
.coin-inside {
  animation: coinInertia 2.8s cubic-bezier(0.45, 0.05, 0.55, 0.95) infinite alternate;
  animation-delay: -0.2s; /* ایجاد حس اینرسی مایع */
}
.ambient-aura {
  animation: auraPulse 3.5s ease-in-out infinite;
}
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

/* تم روشن متناظر موبایل (Sleek Modern Light - High Precision Fintech) */
:root[data-theme="light"] {
  --bg-primary: #F4F6F9;          /* بوم اصلی اپلیکیشن روشن، مینیمال و پاکیزه */
  --bg-surface: #FFFFFF;          /* کارت‌های سفید مات با سایه نرم و بدون براقیت زننده */
  --bg-surface-elevated: #EDF2F7; /* فیلدهای ورودی لمسی، کپسول‌ها و باکس‌های ثانویه */
  --bg-surface-border: #E2E8F0;   /* خطوط مرزی بسیار ظریف ۱ پیکسلی دور کارت‌ها */
  
  --ink-primary: #0F172A;         /* عناوین، ارقام درشت، مبالغ کلیدی و بولد */
  --ink-secondary: #475569;       /* زیرعنوان‌ها، دسته‌بندی‌ها و لیبل‌های اطلاعاتی */
  --ink-tertiary: #94A3B8;        /* پلیس‌هولدرها، زمان‌ها و متون کم‌اهمیت */
  
  --accent-primary: #0D9488;      /* سبز زمردی تیره عمیق با کنتراست بالای WCAG AAA */
  --accent-soft: #CCFBF1;         /* پس‌زمینه چیپ‌ها و بج‌های موفقیت در تم لایت */
  --accent-ink: #042F2E;          /* رنگ متن روی بج‌ها و دکمه‌های پررنگ */
  
  --income: #0D9488;              /* سبز درآمد در تم روشن (خوانا و پررنگ) */
  --expense: #E11D48;             /* قرمز مرجانی هزینه و خروجی‌ها */
  --warning: #D97706;             /* زرد-نارنجی هشدارها و سررسیدها */
  --danger: #DC2626;              /* رنگ حذف، خطا و هشدارهای امنیتی */
  
  /* سایه‌ها و عمق در تم روشن */
  --shadow-card: 0 4px 20px -2px rgba(15, 23, 42, 0.05), 0 2px 6px -1px rgba(15, 23, 42, 0.03);
  --shadow-float: 0 12px 32px -4px rgba(13, 148, 136, 0.25);
  --shadow-sheet: 0 -10px 40px rgba(15, 23, 42, 0.08);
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
  bookId?: string;                  // شناسه دفتر مالی فعال (جهت تفکیک کامل دفاتر)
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
  bookId?: string;                  // شناسه دفتر مالی (برای اختصاص حساب به دفتر خاص)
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
  bookId?: string;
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
  bookId?: string;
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
  bookId?: string;
}

// مدل وام و تسهیلات (Full Loan Lifecycle)
export interface LoanItem {
  id: string;                       // 'ln_' + uuid
  name: string;                     // مثال: 'وام مسکن'
  lenderName?: string;              // نام بانک یا صندوق قرض‌الحسنه
  principal: number;                // اصل مبلغ وام (P)
  payment: number;                  // مبلغ هر قسط ماهانه (A)
  months: number;                   // تعداد کل اقساط (n)
  paid: number;                     // اقساط پرداخت‌شده تاکنون
  startDate: string;                // تاریخ شمسی یا میلادی شروع دریافت وام
  endDate: string;                  // تاریخ شمسی پایان و تسویه کامل اقساط
  dueDay: number;                   // روز سررسید در هر ماه (مثال: ۵ ام هر ماه)
  next: string;                     // تاریخ سررسید دقیق قسط بعدی
  accId?: string;                   // حسابی که قسط از آن کسر و پرداخت می‌شود
  makeRule: boolean;                // تبدیل به قانون تکراری خودکار
  bookId?: string;                  // دفتر مالی مربوطه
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

### ۶. موتور محاسبه جدول استهلاک اقساط وام (Amortization Schedule Engine)
برای هر وام با اصل مبلغ $P$، تعداد کل اقساط $n$، نرخ سود ماهانه $r$ و مبلغ قسط ماهانه $A$:
- در هر قسط $k$ (از ۱ تا $n$):
  $$I_k = B_{k-1} \cdot r \quad (\text{سهم سود قسط})$$
  $$P_k = A - I_k \quad (\text{سهم اصل قسط})$$
  $$B_k = B_{k-1} - P_k \quad (\text{باقیمانده بدهی})$$
- **محاسبه تاریخ تقویمی سررسید:**
  محاسبه ماه و سال هر قسط متناسب با تقویم فعال (جلالی / میلادی) بر اساس ماه شروع $M_0$ و روز سررسید $D_{\text{due}}$:
  $$M_k = (M_0 + k - 1) \pmod{12} + 1, \quad Y_k = Y_0 + \lfloor (M_0 + k - 1) / 12 \rfloor$$
- **دسته‌بندی وضعیت قسط:**
  - `پرداخت‌شده`: $k \le \text{paidInstallments}$
  - `سررسید جاری`: $k = \text{paidInstallments} + 1$
  - `اقساط آتی`: $k > \text{paidInstallments} + 1$
- **کارت‌های شاخص کلیدی مالی (KPI Header):**
  - اصل وام: $P$
  - کل سود پرداختی: $\sum_{k=1}^n I_k = (n \times A) - P$
  - مجموع کل بازپرداخت: $n \times A$

### ۷. موتور پشتیبان‌گیری ابری گوگل درایو (Google Drive Cloud Backup Engine)
- **مقصد ذخیره‌سازی:** پوشه اختصاصی `Google Drive > HesabKetab_Backups` در حساب گوگل متصل کاربر.
- **انتخابگر دوره همگام‌سازی ۴ حالته:** تب‌های کپسولی افقی شامل `[ روزانه | هفتگی | ماهانه | غیرفعال ]`.
- **اعتبارسنجی رمزنگاری و جامعیت داده:**
  هر فایل بک‌آپ با هش SHA-256 رمزنگاری می‌شود:
  $$\text{Checksum} = \text{SHA-256}(\text{JSON Payload})$$
  هنگام عملیات بازیابی (Restore)، ابتدا چک‌سام دریافتی مجدداً محاسبه و در صورت تطابق ۱۰۰٪، داده‌های برنامه بازنشانی می‌شوند.

### ۸. سیستم اعلان و یادآوری سررسید اقساط (Installment Due Notifications)
- امکان فعال/غیرفعال‌سازی اختصاصی یادآور اقساط.
- تنظیم بازه زمانی ارسال پیش از موعد: `[ همان روز | ۱ روز قبل | ۲ روز قبل | ۳ روز قبل | ۵ روز قبل | ۷ روز قبل ]`.
- محاسبه زمان شلیک اعلان: $T_{\text{notify}} = T_{\text{due}} - (\text{leadDays} \times 86400 \text{s})$.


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
* **کارت عمومی و بومی‌سازی:** 
  - انتخابگر زبان (`فارسی / English`) با تغییر جهت خودکار کل برنامه بین RTL و LTR.
  - ظاهر و پوسته (`روشن / تاریک / پیرو سیستم`).
  - انتخابگر نوع تقویم (`شمسی (جلالی) / میلادی`) همراه با همگام‌سازی هوشمند با زبان انتخابی.
  - رنگ اکسنت اصلی و واحد پول پیش‌فرض (`تومان / ریال / دلار`).
* **کارت اعلان‌ها و یادآوری اقساط وام:** سوییچ فعال‌سازی اعلان‌ها و انتخاب زمان هشدار (`همان روز، ۱، ۲، ۳، ۵، ۷ روز قبل از موعد سررسید قسط`).
* **کارت پشتیبان‌گیری ابری گوگل درایو (Google Drive Cloud Backup):**
  - نشانگر وضعیت با نقطه نئونی پالس‌دار `● فعال` / `غیرفعال`.
  - کارت حساب متصل جیمیل با نمایش ایمیل در جهت LTR و دکمه تک‌کلیکه «قطع اتصال» / «اتصال به حساب گوگل».
  - نمایش شفاف مسیر پوشه ابری: `Drive > HesabKetab_Backups`.
  - انتخابگر کپسولی ۴ حالته دوره همگام‌سازی خودکار: `[ روزانه | هفتگی | ماهانه | غیرفعال ]`.
  - کارت لاگ امنیتی با تاریخ آخرین همگام‌سازی، برچسب «سالم و تأییدشده» و تراشه چک‌سام کریپتوگرافی SHA-256.
  - دکمه‌های اقدام دوگانه: «پشتیبان‌گیری اکنون» و «بازیابی از درایو» با دیالوگ تاییدیه و جایگزینی امن اطلاعات.
* **کارت پشتیبان‌گیری محلی و آفلاین:** خروجی مستقیم فایل رمزنگاری‌شده با الگوریتم `AES-256-GCM` و مشتق‌سازی `PBKDF2` (با ۱۵۰,۰۰۰ دور تکرار) روی حافظه دستگاه و امکان بازیابی آن.
* **کارت دفاتر مالی چندگانه (Multi-Book Management):** امکان ایجاد، ویرایش و سوییچ سریع میان دفاتر مالی مجزا (مثلاً: شخصی، کاری، فروشگاه، مسافرت) با ایزوله‌سازی ۱۰۰٪ قطعی تمام حساب‌ها، تراکنش‌ها، وام‌ها، اشخاص و اهداف در دفتر مربوطه.
* **کارت امنیت:** تنظیم یا تغییر پین ۴ رقمی، فعال‌سازی بیومتریک، تنظیم زمان قفل خودکار.

---

## 🔒 بخش ۷: امنیت، رمزنگاری و پایداری داده (Security & Offline Engine)

1. **کلید اصلی پایگاه داده محلی:** `hesabketab.v1` (با پشتیبانی از بازیابی کلیدهای قبلی) در حافظه محلی گوشی.
2. **کلید نسخه پشتیبان اضطراری:** `hesabketab.v1.bak` قبل از اعمال هر تغییر حساس.
3. **پایگاه داده رسیدها:** IndexedDB با نام `hesabketab` و مخزن `receipts` (تصاویر JPEG با ابعاد حداکثر ۱۲۸۰px و کیفیت 0.7).
4. **قانون ایزوله‌سازی و اسکوپینگ دفاتر مالی (Multi-Book Scoping Rule):** کلیه موجودیت‌های داده (`Account`, `Person`, `Asset`, `Goal`, `Loan`, `Transaction`) به صورت اجباری فیلد `bookId: String` دفتر مالی فعال جاری را به ارث می‌برند. سیستم در زمان ثبت هر داده، صحت انطباق `bookId == activeBookId` را تضمین می‌کند تا هیچ داده‌ای در دفتر دیگر نمایش داده نشده یا مفقود نگردد.
5. **مشخصات فنی رمزنگاری بکاپ:**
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
- [ ] نوار ناوبری پایین در حالت روشن (Light Mode) دارای بردر جداکننده بالا، سایه نرم و کپسول انیمیشنی فعال باشد.
- [ ] جدول استهلاک وام شامل تاریخ دقیق سررسید هر قسط (شمسی و میلادی)، بج‌های وضعیتی ۳گانه (پرداخت‌شده، سررسید جاری، آتی) و کارت‌های KPI مالی باشد.
- [ ] پشتیبان‌گیری در گوگل درایو در پوشه `Google Drive > HesabKetab_Backups` با فرکانس‌های ۴گانه کپسولی و چک‌سام SHA-256 با قابلیت بازیابی امن پیاده‌سازی شود.
- [ ] سیستم اعلان و یادآوری اقساط با انتخاب روزهای قبل از سررسید (۰، ۱، ۲، ۳، ۵، ۷ روز) فعال باشد.
- [ ] زبان برنامه (فارسی / انگلیسی) کل اپلیکیشن را بین RTL و LTR سوئیچ کرده و تقویم به شکل هوشمند همگام گردد.
- [ ] داده‌ها در دفاتر مالی جدید کاملاً ایزوله و پایدار ذخیره شده و هیچ حسابی مفقود نشود.
- [ ] هیچ صفحه‌ای فاقد استیت‌های خالی (Empty States) جذاب با آیکون‌های وکتور نباشد.
- [ ] محاسبه سود وام‌ها دقیقاً بر اساس معادله تنصیف عددی ۸۰ تکراره انجام شود.
- [ ] در تراکنش‌های قرضی، اثر ثبت «قرض دادم» بر افزایش طلب و «پس گرفتم» بر تسویه شخص به طور خودکار اعمال گردد.
- [ ] مبالغ عددی در سراسر اپ با اعداد فارسی و با جداکننده سه رقم سه رقم (`۳,۸۰۰,۰۰۰ تومان`) فرمت شوند.
- [ ] فیلدهای ورودی دارای اعتبارسنجی ارقام نامعتبر یا مقادیر منفی غیرمجاز باشند.
- [ ] اپلیکیشن بدون اینترنت ۱۰۰٪ پایدار بوده و کلیه امکانات بدون سرور خارجی کار کنند.

