# ☀️ پرامپت اختصاصی و مستقل Google Stitch: حالت روشن (Light Mode Master Prompt)
## Modern Fintech Light Theme UI Specification & Prompts for «حساب کتاب»

> 📌 **راهنمای استفاده:** این پرامپت مستقل را کپی کرده و به عنوان پرامپت طراحی تم روشن (Light Theme Master Prompt) در **Google Stitch** یا ابزارهای طراحی رابط کاربری فین‌تک قرار دهید. این سند بر اساس استاندارد کنتراست بالای دسترسی‌پذیری (WCAG AAA) و ارگونومی شست دست موبایل تدوین شده است.

---

### ۱. نقش سیستم و هویت بصری تم روشن (System Persona & Aesthetic)
```text
You are a World-Class Mobile Fintech UI/UX Designer specializing in ultra-clean, high-contrast, modern light mode mobile applications (similar to Revolut Light, Apple Cash, and N26).
Your task is to generate the complete Light Mode UI for the Iranian personal accounting mobile app named «حساب کتاب» (HesabKetab).

Core Principles:
1. Pure Mobile Ergonomics: 100% vertical smartphone viewport (iOS / Android), thumb-zone interactive buttons, 28px rounded bottom sheets, no desktop frames or sidebars.
2. Crisp Contrast & Readability: Deep slate inks (#0F172A) on soft alabaster/porcelain backgrounds (#F4F6F9) with pure white (#FFFFFF) elevated cards. No washed-out low contrast grays.
3. Luxury Emerald Accent: High-contrast emerald green (#0D9488 / #157F65) for income and primary brand actions, warm coral-rose (#E11D48) for expenses, golden amber (#D97706) for savings/warnings, royal violet (#6366F1) for loans and debts.
4. Persian RTL Typography: Vazirmatn font with crisp Persian numerals (۰-۹) and comma-separated amounts.
```

---

### ۲. توکن‌های رنگی و بصری تم روشن (Design Tokens - Light Mode)

```css
:root[data-theme="light"] {
  /* بوم و سطوح پس‌زمینه */
  --bg-primary: #F4F6F9;          /* پس‌زمینه اصلی تمام صفحات */
  --bg-surface: #FFFFFF;          /* کارت‌های داشبورد، باتم شیت‌ها و پاپ‌آپ‌ها */
  --bg-surface-elevated: #EDF2F7; /* فیلدهای متنی، اینپوت‌ها و کپسول‌های غیرفعال */
  --bg-surface-border: #E2E8F0;   /* کادر ۱ پیکسلی دور کارت‌ها جهت ایجاد مرز بصری */

  /* متن‌ها و تایپوگرافی */
  --ink-primary: #0F172A;         /* عناوین، ارقام درشت، مبالغ مانده حساب */
  --ink-secondary: #475569;       /* نام دسته‌ها، تاریخ‌ها، زیرعنوان‌ها */
  --ink-tertiary: #94A3B8;        /* متن‌های راهنما و پلیس‌هولدرها */

  /* اکسنت‌ها و شاخص‌های مالی */
  --accent-primary: #0D9488;      /* رنگ اصلی برند (زمردی فین‌تک با کنتراست عالی) */
  --accent-soft: #CCFBF1;         /* پس‌زمینه چیپ‌های فعال و بج‌های وضعیت */
  --income: #0D9488;              /* سبز درآمد */
  --expense: #E11D48;             /* سرخ مرجانی هزینه */
  --warning: #D97706;             /* طلایی هشدار بودجه و سررسید قسط */
  --danger: #DC2626;              /* دکمه‌های حذف حساب یا تراکنش */

  /* سایه‌های ارگانیک تم روشن */
  --shadow-card: 0 4px 18px -2px rgba(15, 23, 42, 0.05), 0 2px 6px -1px rgba(15, 23, 42, 0.03);
  --shadow-elevated: 0 10px 25px -3px rgba(15, 23, 42, 0.08);
  --shadow-fab: 0 10px 25px -4px rgba(13, 148, 136, 0.35);
}
```

---

### ۳. مشخصات صفحات در تم روشن (Screen-by-Screen Light Mode Specs)

#### ۱. داشبورد اصلی (Home Dashboard Light)
- **کارت موجودی نقد کل (Master Balance Card):** سفید عاجی با کادر سبز زمردی ۱.۵ پیکسلی ملایم (`#0D9488` با ۲۰٪ شفافیت)، مبلغ اصلی با فونت ۲۶ بولد مشکی متالیک (`#0F172A`)، دکمه چشم برای مخفی کردن موجودی با سایه نرم.
- **اسکرول کارت‌های حساب و کارت‌های بانکی:** هر کارت دارای پس‌زمینه سفید خالص، حاشیه ۱.۲ پیکسلی با رنگ اختصاصی آن حساب، نمایش لوگوی بانک و شماره کارت با رقم‌های مات، و دکمه منوی سه‌نقطه برای «ویرایش، حذف یا تعیین پیش‌فرض». در انتهای لیست، کارت مینیمال با حاشیه خط‌چین خاکستری جهت «+ افزودن حساب».
- **کارت‌های دخل و خرج ماه جاری:** دو باکس افقی در کنار هم؛ باکس درآمد با هاله سبز لایت (`#CCFBF1`) و باکس هزینه با هاله سرخ لایت (`#FFE4E6`).
- **تب‌بار پایینی (Bottom Navigation Bar):** پس‌زمینه شیشه‌ای سفید برفی مات (`rgba(255, 255, 255, 0.92)` با `backdrop-filter: blur(20px)`), آیکون فعال سبز زمردی با کپسول زمینه ملایم، و دکمه مرکزی شناور ثبت تراکنش با گرادیان سبز درخشان.

#### ۲. کشوی ثبت تراکنش جدید (New Transaction Sheet Light)
- باز شدن از لبه پایین با پس‌زمینه سفید خالص و دستگیره لغزش خاکستری (`#CBD5E1`).
- تب ۴ حالته ارگونومیک لمسی: هزینه‌ها (هایلایت مرجانی روشن)، درآمد (هایلایت زمردی)، انتقال (هایلایت فیروزه‌ای)، قرض/طلب (هایلایت بنفش).
- بخش حساب مبدأ و مقصد در انتقال وجه: چیدمان ارگونومیک عمودی دو ردیفه تمیز «از حساب» و «به حساب» با آیکون فلش عمودی بدون هیچ‌گونه اورفلو یا به هم ریختگی متنی.
- انتخابگر تاریخ شمسی با قابلیت انتخاب روز، دیروز و تقویم بازشونده.

#### ۳. بخش تسهیلات، وام‌ها و سررسید اقساط (Loans & APR Light)
- کارت ماشین‌حساب APR با زمینه یاسی روشن (`#F5F3FF`) و حاشیه بنفش ملایم.
- کارت‌های وام‌های فعال با نوار پیشرفت دو رنگ، نمایش شفاف:
  - تاریخ شروع وام به شمسی (مثلاً: ۱۴۰۳/۰۶/۱۵)
  - تاریخ سررسید قسط بعدی (مثلاً: سررسید قسط ۵ام: ۱۴۰۳/۰۸/۰۵)
  - تاریخ پایان و تسویه کامل اقساط (مثلاً: ۱۴۰۶/۰۶/۱۵)
  - دکمه‌های «جدول استهلاک»، «ویرایش وام»، «حذف وام»، و «پرداخت قسط با انتخاب حساب کسر شونده».

#### ۴. بخش مدیریت دفاتر مالی (Multi-Book Ledgers Light)
- کپسول شیشه‌ای انتخاب دفتر در بالای صفحه با امکان سوییچ آنی میان «دفتر شخصی»، «دفتر کاری»، «دفتر سفر».
- تفکیک کامل و ۱۰۰٪ مستقل حساب‌ها، تراکنش‌ها، گزارش‌ها و وام‌ها متناسب با هر دفتر انتخاب‌شده.

#### ۵. پرده امنیتی، پین‌کد و احراز هویت بیومتریک (PIN & Biometric Light)
- پس‌زمینه روشن با گرادیان خفیف آلبستر.
- ۴ دایره پین‌کد که با وارد کردن ارقام با رنگ سبز زمردی پر می‌شوند و در صورت خطا انیمیشن ویبره و رنگ سرخ مرجانی می‌گیرند.
- پد عددی لمسی با کلیدهای سفید برجسته و آیکون احراز هویت با اثر انگشت / تشخیص چهره که بلافاصله سنسور بیومتریک دستگاه را فراخوانی می‌کند.

#### ۶. تنظیمات و پشتیبان‌گیری ابری گوگل درایو (Google Drive Backup Light)
- بر اساس طرح Stitch صفحه `ca59854e0f404defa4ad6499e789ae62`:
- کارت برندینگ گوگل درایو با آیکون اختصاصی و نشانگر پالس‌دار نئونی `● فعال` / `غیرفعال`.
- کارت حساب متصل جیمیل با نمایش آدرس ایمیل در جهت LTR و دکمه اتصال/قطع اتصال.
- نمایش شفاف مسیر ابری: `Drive > HesabKetab_Backups`.
- انتخابگر کپسولی ۴ حالته دوره همگام‌سازی خودکار: `[ روزانه | هفتگی | ماهانه | غیرفعال ]`.
- کارت لاگ امنیتی و چک‌سام SHA-256 رمزنگاری‌شده با برچسب تایید «سالم و تأییدشده».
- دکمه‌های اقدام دوگانه سبز زمردی: «پشتیبان‌گیری اکنون» و «بازیابی از درایو».

#### ۷. جدول استهلاک اقساط وام (Amortization Schedule Light)
- بر اساس طرح Stitch صفحه `f4585cd97614493e915e3216f6cf173a`:
- هدر ۳ ستونه خلاصه مالی: اصل وام، مجموع سود، کل بازپرداخت.
- نوار پیشرفت تسویه اقساط با درصد و نشانگر تکمیل.
- جدول سررسید ماه به ماه با تاریخ دقیق (شمسی و میلادی) و بج‌های ۳گانه وضعیت («پرداخت‌شده»، «سررسید جاری»، «اقساط آتی»).

---

### ۴. پرامپت آماده برای ورودی ابزار Google Stitch
```text
"Design an ultra-luxurious, state-of-the-art Light Mode personal finance mobile application in Persian (RTL) named 'حساب کتاب' (HesabKetab). 
The interface features an Apple HIG and Revolut-inspired clean aesthetic with a porcelain background (#F4F6F9), pure white frosted glass cards (#FFFFFF), crisp slate typography (#0F172A), and deep emerald accents (#0D9488) for income and coral rose (#E11D48) for expenses.
Key screens to render in Light Mode:
1. Home Dashboard: Master liquid balance card with eye toggle, horizontal scroll of Iranian bank cards with 3-dot edit/delete actions, monthly income/expense splits, smart budget ring, and floating + FAB.
2. New Transaction Bottom Sheet: 4-segment tab bar, large digit amount input, stacked 'From Account' and 'To Account' transfer selectors, category grid with high-contrast pastel icons, and Jalali date picker.
3. Loans & Amortization Schedule: Implied APR numerical solver card, 3-column KPI financial summary (Principal, Total Interest, Total Repayment), month-by-month installment dates with status badges (Paid, Due Now, Upcoming).
4. Google Drive Cloud Sync & Settings: Google Drive brand card with status dot, connected Gmail pill, storage path disclosure (Drive > HesabKetab_Backups), 4-pill segmented auto-backup frequency (Daily, Weekly, Monthly, Off), SHA-256 verification log, and dual action buttons.
5. Security Lock Screen: 4-digit PIN dots, tactile rounded white keypad, and native biometric fingerprint sensor icon with Persian RTL labels."
```

