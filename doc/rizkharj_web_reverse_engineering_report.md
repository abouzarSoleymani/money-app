# 🌐 گزارش جامع کالبدشکافی و مهندسی معکوس RizKharj بر اساس استاندارد ۸ ارکان REA
## Comprehensive Reverse Engineering & Architectural Blueprint: RizKharj Web Application (v1.24.0-2de4664a50)
### منطبق بر پروتکل جامع REA Web Suite (نسخه ۴.۰) و راهنمای بازنویسی به Next.js 15+ & TypeScript

---

## 📋 مشخصات شناسنامه‌ای پروژه و هدف (Target Identity & Metadata)

* **نام سامانه (Target Application):** ریزخرج (RizKharj - سابقاً Dakhl / DakhlOKharj)
* **آدرس هدف (Target URL):** `https://rizkharj.com/app/?lang=fa`
* **نسخه رانتایم شناسایی‌شده (Runtime Build):** `v1.24.0-2de4664a50`
* **هش یکتای سورس اصلی (Source SHA-256):** `e54f0570f34a0d7bc6897ba98b02c1840840d14d539222dfe7e03b31efc8a5f`
* **نوع معماری (Architecture Paradigm):** اپلیکیشن وب پیشرونده تک‌صفحه‌ای با اولویت حافظه محلی و حفظ حریم خصوصی ۱۰۰٪ (Zero-Knowledge, Offline-First, Local-First PWA)
* **پشته فناوری اصلی (Target Stack):** Vanilla JavaScript (ES6+), Vanilla CSS (با سیستم توکن‌های پیشرفته و CSS Variables), IndexedDB, Service Worker API
* **فریمورک و پشته مقصد برای بازسازی (Target Framework):** Next.js 15+ (App Router) + TypeScript (Strict Mode) + Tailwind CSS + Lucide Icons + Radix UI

---

## 🏛️ ماتریس کالبدشکافی ارکان ۸‌گانه REA (8-Pillar REA Deep Audit)

```mermaid
graph TD
    Target["🌐 rizkharj.com/app/?lang=fa"] --> P0["رکن ۰: کراول، انگشت‌نگاری و روتینگ"]
    Target --> P1["رکن ۱: مانیفست، سئو و امنیت PWA"]
    Target --> P2["رکن ۲: بازیابی سورس‌کد و آناتومی ماژول‌ها"]
    Target --> P3["رکن ۳: توپولوژی DOM و ماشین حالت ۲۰۰ اکشنی"]
    Target --> P4["رکن ۴: سیستم طراحی، توکن‌ها و ۳۴۴ آیکون"]
    Target --> P5["رکن ۵: ممیزی WebAssembly (بررسی سلبی)"]
    Target --> P6["رکن ۶: ترافیک شبکه، API و همگام‌سازی"]
    Target --> P7["رکن ۷: وضعیت، ذخیره‌سازی محلی و رمزنگاری AES"]
    Target --> P8["رکن ۸: پالایش شخص ثالث و ماتریس پوشش بازسازی"]
```

---

### رکن ۰: کراول، انگشت‌نگاری و رهیابی هدف (Crawl, Fingerprinting & Target Routing)

#### ۱. انگشت‌نگاری فناوری هدف (Fingerprint Analysis)
بررسی هدرهای HTTP سرور، ساختار پاسخ خام و سورس اولیه نشان می‌دهد که:
* **سرور میزبان:** لایه توزیع محتوای کلودفلر/سرور استاتیک بدون SSR در سمت بک‌اند.
* **الگوی رندر اولیه (Initial Render):** بارگذاری اولیه یک سند اسکلت خالص (Static App Shell) به حجم ۹۶۰ کیلوبایت حاوی کدهای درون‌برنامه‌ای (Inlined CSS & Inlined JavaScript) جهت به حداکثر رساندن سرعت لود اولیه و کارکرد ۱۰۰٪ آفلاین.
* **الگوی روتینگ:** روتینگ داخلی مبتنی بر پارامتر کوئری (`?lang=fa`) و متغیرهای حافظه بدون وابستگی به روت‌های سنتی سرور.
  * روت‌های مجازی شناسایی‌شده:
    * `/` (Home / Dashboard)
    * `/tx` (Transactions / Monthly List & Jalali Calendar Grid)
    * `/reports` (Financial Analytics, Trends, Cashflow & Forecast)
    * `/settings` (Preferences, Accounts, Categories, Security, Backup)
    * `/onboarding` (Language, Currency, Calendar Initialization)
    * `/lock` (Security PIN Screen with Biometrics Interface)

---

### رکن ۱: کالبدشکافی مانیفست، سئو و هدرهای امنیتی (Manifest, SEO & Headers Audit)

#### ۱. مانیفست اپلیکیشن پیشرونده (`manifest.json`)
تحلیل قطعی فایل دانلودشده روی دیسک (`public/manifest.json`):
```json
{
  "name": "RizKharj",
  "short_name": "RizKharj",
  "description": "ریزِ خرج‌هات، بی‌دردسر",
  "start_url": "./",
  "scope": "./",
  "display": "standalone",
  "orientation": "any",
  "background_color": "#F3F5F8",
  "theme_color": "#253547",
  "lang": "fa",
  "dir": "rtl",
  "icons": [
    { "src": "icon-192.png", "sizes": "192x192", "type": "image/png" },
    { "src": "icon-512.png", "sizes": "512x512", "type": "image/png" },
    { "src": "icon-512-maskable.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable" }
  ]
}
```

#### ۲. تحلیل استراتژی آفلاین در Service Worker (`sw.js`)
* **نام کش‌های اپلیکیشن:**
  * کش هسته و اسکلت: `'rizkharj-1.24.0-2de4664a50'`
  * کش فونت‌های وب: `'dakhl-fonts'`
* **استراتژی کش‌گذاری (Caching Strategy):**
  * برای درخواست ناوبری (`mode: 'navigate'`): استراتژی **Network First with Cache Fallback**. در صورت قطعی اینترنت، فوراً اسکلت برنامه از کش بازگردانی می‌شود.
  * برای فونت‌های گوگل (`fonts.googleapis.com` و `fonts.gstatic.com`): استراتژی **Stale-While-Revalidate with Persistent Cache**.
  * برای دارایی‌های ریشه (`CORE`): کش‌گذاری کامل آیکون‌ها و مانیفست در فاز `install`.

#### ۳. متادیتا و هدرهای امنیتی
* متا تگ‌های ارگونومیک موبایل: `viewport-fit=cover`, `interactive-widget=resizes-content` جهت مدیریت بالا آمدن کیبورد در گوشی‌های همراه بدون به هم ریختن چیدمان کارت‌ها.
* تم رنگی متناسب با تم سیستم:
  * روشن: `#253547`
  * تاریک: `#1B2A3D`

---

### رکن ۲: بازیابی سورس‌کد و کالبدشکافی معماری برنامه (Source Recovery & Architecture Anatomy)

کدهای جاوااسکریپت برنامه به صورت یک فایل یکپارچه با ۸۵۲ کیلوبایت حجم و ۳۸۴۱ خط استخراج گردید. تحلیل معماری ماژول‌ها نشان‌دهنده ساختار بسیار دقیق، تست‌شده و ماژولار زیر است:

```mermaid
graph LR
    subgraph CoreEngine [هسته محاسباتی و داده]
        State[State Manager V7]
        Jalali[Jalali 33-Year Calendar]
        Currency[156 Currencies & FX Rates]
        Crypto[AES-GCM / PBKDF2 Engine]
    end
    subgraph BusinessLogic [منطق تجاری مالی]
        Loan[Loan Annuity & Implied APR]
        Debt[Snowball & Avalanche Planner]
        Forecast[EOM Variable Spending Predictor]
        Family[Shared Expenses & Partner Split]
        Rollover[Budget Rollover & Ledger]
    end
    subgraph StorageLayer [لایه ذخیره‌سازی محلی]
        LS[LocalStorage dakhlokharj.v1]
        IDB[IndexedDB receipts 1280px]
        Cloud[LWW Cloud Sync Engine]
    end
    subgraph UIComponents [رابط کاربری و تعامل]
        Layout[Adaptive 3-Column Desktop Grid]
        Sheets[Docked Desktop Panel / Mobile Drawer]
        Actions[203 Delegated Action Dispatcher]
    end
    CoreEngine --> BusinessLogic
    BusinessLogic --> StorageLayer
    BusinessLogic --> UIComponents
```

#### ساختار فایل‌ها و توابع کلیدی شناسایی‌شده در سورس:
1. **دیکشنری سه‌زبانه i18n (`T`):** پشتیبانی از ۳ زبان فارسی (`fa`)، انگلیسی (`en`) و آلمانی (`de`) با بیش از ۵۰۰ کلید واژه برای هر زبان.
2. **ثبت تغییرات نسخه‌ها (`CHANGELOG`):** نگهداری سابقه تغییرات از نسخه ۱.۰.۰ تا ۱.۲۴.۰ به صورت ساختاریافته.
3. **موتور تقویم جلالی:** الگوریتم دوره ۳۳ ساله بدون وابستگی به هیچ کتابخانه سنگین جانبی.
4. **سیستم چنددفتری (Multi-Book System):** قابلیت سوییچ بین دفاتر مالی مجزا (`BOOKS = {active: 'main', list: [{id: 'main', name: ''}]}`) با ایزوله‌سازی تراکنش‌ها و اشتراک‌گذاری تنظیمات دستگاهی.

---

### رکن ۳: توپولوژی DOM، رفتار تعاملی و ماشین حالت (DOM, Interactions & Action Topology)

#### ۱. چیدمان واکنشی سه‌ستونه دسکتاپ و تلفن همراه
چیدمان بر اساس اتریبیوت `data-layout` روی تگ `html` به صورت پویا بین ۳ حالت تغییر می‌کند:
1. **حالت دسکتاپ (`html[data-layout="desk"]`):**
   * چیدمان گرید ۳ ستونه:
     $$\text{Grid Template} = [232\text{px (سایدبار)}, \quad 480\text{px}-640\text{px (داشبورد مرکزی)}, \quad 320\text{px}-420\text{px (پنل ثابت داک‌شده راست)}]$$
   * در حالت سایدبار باریک (`data-side="narrow"`): عرض ستون اول به ۷۶ پیکسل کاهش می‌یابد.
   * **نوآوری برجسته رابط کاربری:** فرم‌ها، جزئیات تراکنش‌ها، کشوی انتخاب ارز و تنظیمات در ستون سوم (`#panel`) باز می‌شوند و هیچ مدال شناوری روی محتوای اصلی باز نمی‌شود.
2. **حالت تبلت (`html[data-layout="tab"]`):**
   * گرید ۲ ستونه: سایدبار باریک ۷۶ پیکسلی + ستون محتوا. پنل جزئیات به صورت شیت شناور از سمت راست باز می‌شود.
3. **حالت تلفن همراه (`html[data-layout="phone"]`):**
   * عرض صفحه حداکثر ۴۸۰ پیکسل در مرکز صفحه با کادر ظریف. ناوبری از طریق نوار تب پایین (`.tabbar`) و پنل‌ها به صورت کشوی لغزنده از پایین (Bottom Sheet).

#### ۲. ماشین حالت رویدادها (Delegated Event Architecture)
تمامی کلیک‌ها و تعاملات در برنامه از طریق اتریبیوت `data-action` در قالب یک Event Listener واحد مدیریت می‌شوند.
* **تعداد اکشن‌های منحصر‌به‌فرد کشف‌شده:** ۲۰۳ اکشن فعال (لیست کامل در `parity_ledger.md`).
* **انیمیشن‌ها و میکرو-اینتراکشن‌ها:**
  * لرزش کارت همراه با حلقه درخشان رنگ اکسنت (`rkPnlNo` و `rkPnlRing`) در صورت کلیک خارج از فرم ذخیره‌نشده.
  * انیمیشن لغزش نرم صفحات (`rkVtR` و `rkVtL`).

---

### رکن ۴: سیستم طراحی، توکن‌ها و کاتالوگ آیکون‌ها (Design Tokens & Typography)

#### ۱. پالت متغیرهای CSS استخراج‌شده
سامانه از ۲ تم رنگی کامل (روشن و تاریک) و ۵ پالت رنگی اکسنت قابل انتخاب پشتیبانی می‌کند:

| متغیر CSS | تم روشن (Light) | تم تاریک (Dark - پیش‌فرض) | توضیحات کاربردی |
| :--- | :--- | :--- | :--- |
| `--bg` | `#F3F5F8` | `#0F1720` | پس‌زمینه سراسری صفحه |
| `--surface` | `#FFFFFF` | `#182330` | کارت‌های داشبورد، سایدبار و پنل‌ها |
| `--surface-2` | `#EBEFF4` | `#22303F` | پس‌زمینه اینپوت‌ها و فیلدهای ورودی |
| `--surface-3` | `#DFE5EC` | `#2C3B4C` | سطوح هاور و چیپ‌های غیرفعال |
| `--ink` | `#1B2635` | `#EEF2F6` | رنگ متن اصلی و عناوین |
| `--ink-2` | `#5C6875` | `#A9B4C0` | رنگ متن ثانویه و لیبل‌ها |
| `--ink-3` | `#7E8995` | `#7B8794` | پلیس‌هولدرها و متون کم‌رنگ |
| `--line` | `#E2E7ED` | `#263444` | بردرها و خطوط جداکننده اصلی |
| `--accent` | `#157F65` | `#3FBC99` | رنگ کلیدی پیش‌فرض (سبز نعنایی/تیروزه‌ای) |
| `--income` | `#2A9D82` | `#3FBC99` | شاخص درآمد و مبالغ مثبت |
| `--expense` | `#F0603B` | `#FF7B51` | شاخص هزینه و مبالغ منفی |
| `--warn` | `#8F6207` | `#E0B94A` | هشدار بودجه و سررسیدها |

#### ۲. پالت رنگ‌های تاکیدی (Accents)
* **Teal (پیش‌فرض):** `#3FBC99`
* **Blue:** `#7FA8F0`
* **Purple:** `#B08CE8`
* **Orange:** `#F0A45A`
* **Rose:** `#E88A97`

#### ۳. پالت اسلات‌های رنگی موجودیت‌ها (`--s1` تا `--s9`)
برای حساب‌ها، دسته‌ها و اهداف پس‌انداز:
`#2a78d6` (آبی), `#eb6834` (نارنجی), `#1baf7a` (سبز), `#eda100` (طلایی), `#e87ba4` (صورتی), `#008300` (سبز یشمی), `#4a3aa7` (بنفش), `#e34948` (قرمز), `#8A9793` (خاکستری).

#### ۴. کاتالوگ آیکون‌های برداری (SVG Icons Inventory)
* سورس شامل **۳۴۴ آیکون وکتور SVG بهینه‌شده** با فرمت Lucide درون آبجکت `ICON_DATA` است.
* تمامی این آیکون‌ها در کاتالوگ دارایی‌ها (`doc/rizkharj_assets_catalog.json`) به همراه مسیرهای وکتور استخراج و ذخیره شده‌اند.

---

### رکن ۵: ممیزی WebAssembly (WASM Inspection - بررسی سلبی)

* **نتیجه بررسی باینری:** هیچ فایل باینری `.wasm` یا فراخوانی به `WebAssembly.instantiate` در برنامه وجود ندارد.
* **تحلیل فنی:** تمامی الگوریتم‌های پیچیده مالی (شامل حل عددی تنصیف وام‌ها، تحلیل سناریوی بدهی‌ها، و الگوریتم‌های رمزنگاری AES-GCM) با استفاده از قابلیت‌های مدرن JavaScript موتور مرورگر (مانند Web Crypto API و TypedArrays) با پرفورمنس ۶۰ فریم بر ثانیه اجرا می‌شوند و نیازی به سربار WASM نبوده است.

---

### رکن ۶: مهندسی معکوس شبکه، API و همگام‌سازی (Network & API Contracts)

#### ۱. ممیزی کامل ارتباطات خارجی شبکه
بررسی دقیق سورس نشان می‌دهد که در سراسر برنامه **تنها ۲ درخواست شبکه (fetch)** وجود دارد:
* **اندپوینت واکشی نرخ ارزها:**
  `GET https://api.frankfurter.dev/v1/latest?from={base}&to={codes}`
* این درخواست صرفاً برای دریافت آخرین نرخ ارزهای فیات بین‌المللی نسبت به یکدیگر ارسال می‌شود.
* **قانون ثابت ریال/تومان:** نسبت برابری ۱ تومان = ۱۰ ریال به صورت یک ثابت سخت‌افزاری در کد درج شده و هرگز از هیچ API خارجی استعلام نمی‌شود.
* **نتیجه حریم خصوصی:** هیچ سرور مرکزی برای ذخیره یا تحلیل داده‌های کاربران وجود ندارد.

#### ۲. پروتکل همگام‌سازی ابری و چنددستگاهی (Cloud Sync Engine)
* همگام‌سازی ابری متکی بر لایه کلاینت کاربر (iCloud Drive / Google Drive) از طریق فایل پشتیبان یا پل ارتباطی نیتیو (`Native Bridge`) عمل می‌کند.
* **الگوریتم حل تعارض (Conflict Resolution):** ادغام دقیق مبتنی بر آخرین زمان تغییر (Last-Write-Wins یا LWW) روی هر ظرف ماه (`month container`) و متادیتای ریشه.
* **جداسازی تنظیمات دستگاه:** کلیدهای `pin`, `lang`, `theme`, `accent`, `appIcon`, `faLayout` منحصراً متعلق به هر دستگاه بوده و توسط فایل ابری بازنویسی نمی‌شوند.

---

### رکن ۷: وضعیت، ذخیره‌سازی محلی و موتور رمزنگاری (State, Storage & Crypto)

#### ۱. ساختار ذخیره‌سازی محلی (LocalStorage)
* کلید اصلی پایگاه داده: `dakhlokharj.v1`
* کلید نسخه پشتیبان اضطراری: `dakhlokharj.v1.bak` (که قبل از هر عمل حساس ذخیره می‌شود).
* نسخه اسکیما: `v: 7` (با پشتیبانی از مایگریشن خودکار داده‌های نسخه‌های ۱ تا ۶).

#### ۲. پایگاه داده اسناد و تصاویر رسید (IndexedDB)
* نام پایگاه داده: `dakhlokharj` (نسخه ۱)
* مخزن داده (`ObjectStore`): `receipts`
* پردازش تصویر رسیدها: فشرده‌سازی در کلاینت با حداکثر ابعاد ۱۲۸۰ در ۱۲۸۰ پیکسل و کیفیت JPEG 0.7 قبل از ذخیره.

#### ۳. موتور رمزنگاری پیشرفته فایل‌های پشتیبان (Zero-Knowledge Encryption)
* **الگوریتم رمزنگاری متقارن:** `AES-256-GCM` با تگ اعتبارسنجی ۱۲۸ بیتی و بردار اولیه (IV) تصادفی ۱۲ بایتی.
* **الگوریتم مشتق‌سازی کلید (KDF):** `PBKDF2` با هش `SHA-256` و **۱۵۰,۰۰۰ دور تکرار** جهت مقاومت کامل در برابر حملات Brute-Force و دیکشنری.

---

### رکن ۸: پالایش کدهای شخص ثالث و امنیت (Vendor Pruning & Privacy)

* **ابزارهای تحلیلی و تبلیغاتی کشف‌شده در سورس:** ۰ مورد (فاقد Google Analytics, GTM, Meta Pixel, Hotjar, Sentry).
* برنامه ذاتاً ۱۰۰٪ حریم خصوصی‌محور است و نیازی به پاکسازی اسکریپت‌های ردیابی ندارد.
* استانداردهای امنیتی بانکداری فردی به طور کامل در معماری محلی رعایت شده است.

---

## 🧮 الگوریتم‌ها و فرمول‌های محاسباتی اختصاصی (Core Financial Algorithms)

### ۱. محاسبه نرخ سود واقعی و ضمنی سالانه وام (Implied Loan APR)
معادله ارزش فعلی اقساط مساوی (Annuity):
$$A = \frac{P \cdot r}{1 - (1 + r)^{-n}}$$
چون متغیر $r$ (نرخ سود ماهانه) راه حل مستقیم جبری ندارد، با روش تنصیف عددی (Bisection Method) در ۸۰ تکرار حل می‌شود:

```typescript
export function calculateImpliedLoanAPR(principal: number, monthlyPayment: number, months: number): number {
  const P = principal;
  const A = monthlyPayment;
  const n = months;
  if (P <= 0 || A <= 0 || n <= 0 || A * n <= P * 1.0001) return 0;

  let lo = 0.0;
  let hi = 0.25; // حداکثر فرض نرخ ماهانه ۲۵٪
  for (let i = 0; i < 80; i++) {
    const mid = (lo + hi) / 2;
    const calcPay = (P * mid) / (1 - Math.pow(1 + mid, -n));
    if (calcPay > A) {
      hi = mid;
    } else {
      lo = mid;
    }
  }
  const monthlyRate = (lo + hi) / 2;
  return monthlyRate * 12; // تبدیل نرخ ماهانه به نرخ اسمی سالانه
}
```

---

### ۲. موتور برنامه‌ریزی تسویه بدهی‌ها (Debt Payoff Simulator)
شبیه‌سازی بازپرداخت تجمیعی وام‌ها و قرض‌ها به دو روش **گلوله برفی (Snowball)** و **بهمن (Avalanche)** با انتقال خودکار ظرفیت اقساط تسویه‌شده به بدهی‌های بعدی.

---

### ۳. الگوریتم پیش‌بینی مخارج پایان ماه (End-of-Month Forecast)
تفکیک هزینه‌های ثابت قبوض از مخارج متغیر روزمره:
$$\text{Daily Variable Spending} = \frac{\text{Total Spent} - \text{Fixed Bills Paid}}{\text{Days Passed}}$$
$$\text{Projected Total Expense} = \text{Total Spent} + \text{Upcoming Remaining Bills} + (\text{Daily Variable Spending} \times \text{Days Left})$$

---

### ۴. سیستم تاریخچه بودجه و انتقال مانده (Budget Rollover & Ledger)
* نگهداری سابقه بودجه‌ها به تفکیک تاریخ تغییر در `budgetHist`.
* محاسبه خودکار انتقال مانده بودجه استفاده‌نشده ماه قبل به ماه بعد (اختیاری توسط کاربر).

---

## ⚖️ قانون سه‌گانه شواهد در مهندسی معکوس (Tripartite Evidence Separation)

1. **مشاهدات قطعی (Direct Observations):**
   * سورس کامل اپلیکیشن یک فایل HTML منفرد با کدهای درون‌برنامه‌ای به حجم ۹۶۰ کیلوبایت است.
   * کلید ذخیره‌سازی اصلی `dakhlokharj.v1` و کلید دیتابیس `receipts` در IndexedDB است.
   * ۳۴۴ آیکون Lucide درون آبجکت `ICON_DATA` با مسیرهای SVG وجود دارد.
   * ۱۵۶ ارز جهانی و ۳۴ دسته‌بندی پیش‌فرض در کد تعریف شده‌اند.
   * رمزنگاری فایل بکاپ از PBKDF2 با ۱۵۰,۰۰۰ تکرار و AES-256-GCM استفاده می‌کند.
2. **استنتاج‌های معماری (Architectural Inferences):**
   * تبدیل معماری به Next.js 15 App Router با ساختار Hybrid: صفحات اصلی به عنوان Client Components (به دلیل تکیه کامل بر حافظه محلی لوکال‌استوریج) و کامپوننت‌های اسکلت و سئو به صورت Server Components طراحی می‌شوند.
   * استفاده از `Zod` و `react-hook-form` برای تضمین عدم ورود داده‌های مخرب در فرم تراکنش‌ها و محاسبات مالی.
3. **مجهولات و مرزهای سرور (Unknowns & Server Boundaries):**
   * برنامه فاقد هرگونه سرور اختصاصی است. تنها مرز خارجی، API عمومی فرانکفورتر است که شبیه‌ساز آفلاین در غیاب اینترنت مقادیر ذخیره‌شده محلی را بازمی‌گرداند.

---

## 🏗️ نقشه ساختار پروژه بازسازی‌شده در Next.js 15 (Next.js 15 App Router Blueprint)

```text
rizkharj_nextjs/
├── app/
│   ├── layout.tsx                  # لایوت ریشه، فونت‌های Vazirmatn، تگ‌های سئو و متادیتا
│   ├── page.tsx                    # صفحه فرود / ریدایرکت به تب فعال
│   ├── (dashboard)/
│   │   ├── layout.tsx              # چیدمان ۳ ستونه دسکتاپ (Sidebar, Main, Docked Panel)
│   │   ├── home/page.tsx           # نمای خانه (موجودی، حساب‌ها، بودجه، هزینه‌ها، اشخاص، اهداف)
│   │   ├── tx/page.tsx             # نمای تراکنش‌ها (فهرست ماهانه، تقویم جلالی، فیلترها)
│   │   ├── reports/page.tsx        # نمای گزارش‌ها و نمودارها، پیش‌بینی پایان ماه، خروجی PDF
│   │   └── settings/page.tsx       # نمای تنظیمات و صفحات تو در تو (General, Accounts, Security, Data)
│   ├── manifest.json               # فایل PWA استخراج‌شده
│   └── sw.ts                       # سرویس ورکر بهینه Next.js
├── src/
│   ├── components/
│   │   ├── ui/                     # کامپوننت‌های پایه (Button, Input, Sheet, Modal, Segmented, Pill)
│   │   ├── layout/                 # سایدبار، تب‌بار موبایل، هدر، پنل داک‌شده (#panel)
│   │   ├── forms/                  # فرم تراکنش، شخص، دارایی، حساب، هدف، وام
│   │   ├── calendar/               # تقویم ماهانه شمسی و روزشمار
│   │   └── reports/                # نمودارهای میله‌ای درآمد/هزینه و پیش‌بینی
│   ├── lib/
│   │   ├── state/                  # هوک‌ها و کانتکست‌های مدیریت وضعیت V7
│   │   ├── jalali/                 # هسته تقویم ۳۳ ساله شمسی
│   │   ├── algorithms/             # محاسبات وام، استراتژی‌های بدهی، پیش‌بینی پایان ماه
│   │   ├── crypto/                 # ماژول PBKDF2 و AES-256-GCM
│   │   ├── storage/                # رابط LocalStorage و IndexedDB
│   │   └── rates/                  # کلاینت Frankfurter API با حافظه محلی
│   ├── constants/
│   │   ├── categories.ts           # ۳۴ دسته پیش‌فرض
│   │   ├── currencies.ts           # ۱۵۶ ارز
│   │   └── icons.ts                # ۳۴۴ آیکون وکتور Lucide
│   └── types/                      # تایپ‌های کامل TypeScript
├── public/                         # آیکون‌های PWA استخراج‌شده
└── doc/
    ├── rizkharj_web_reverse_engineering_report.md
    ├── rizkharj_parity_ledger.md
    ├── rizkharj_assets_catalog.json
    └── rizkharj_api_contracts.json
```
