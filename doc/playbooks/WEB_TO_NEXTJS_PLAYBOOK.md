# 🌐 پروتکل جامع و جامع‌الاطراف: مهندسی معکوس هر نوع وب‌سایت و وب‌اپلیکیشن (Web / SPA / SSR / WASM) و بازنویسی ۱۰۰٪ به پشته مدرن (Next.js / TypeScript)
## Universal Master Playbook & Agent Protocol: Reverse Engineering ANY Website to 100% Production-Grade Next.js & TypeScript (v4.0 Complete REA Web Suite Integration)

این سند، استاندارد صنعتی، مستقل از دامنه (Domain-Agnostic) و مرجع جامع برای مهندسی معکوس **هر نوع وب‌سایت و وب‌اپلیکیشن** (داشبوردهای سازمانی، پلتفرم‌های SaaS، فروشگاه‌های آنلاین، صرافی‌ها و پلتفرم‌های معاملاتی، وب‌اپلیکیشن‌های پیش‌رونده PWA، پرتال‌های خبری و بازی‌های وب‌اسمبلی) با تکیه بر **تمام قابلیت‌ها، زیرسیستم‌ها و ابزارهای جعبه‌ابزار رسمی [REA (Reverse Engineer Anything)](https://github.com/morluto/rea)** (اسکیل رسمی `/reverse-engineer-anything`) و بازنویسی ۱۰۰٪ دقیق، کامل و بدون نقص آن به فریمورک **Next.js 15+ (App Router) + TypeScript + Tailwind CSS / Vanilla CSS** است.

این پروتکل با یکپارچه‌سازی **کراول و رصد زنده با Chrome DevTools Protocol (CDP)**، **کالبدشکافی استاتیک باندل‌های JS و سورس‌مپ‌ها با موتور Wakaru**، **دیساسمبل ماژول‌های WebAssembly (WABT/WAT)**، **استخراج دقیق توکن‌های طراحی و CSS Variables**، **مهندسی معکوس ترافیک شبکه (HAR/SAZ/WS)** و **سنجش ریاضی درصد پوشش بازسازی (Reconstruction Coverage)**، هرگونه حدس زدن، فرضیه‌بافی یا تولید کدهای موقت (Stub/Mock) را ریشه‌کن می‌کند.

---

## 🚀 نحوه فراخوانی عمومی (Universal User Prompt Template)

برای آغاز فرآیند روی هر وب‌سایت، تنها کافی است آدرس (URL) به هوش مصنوعی ارائه شود (کاربر نیازی به وارد کردن هیچ توضیح فنی، دامنه یا پشته ندارد):

```markdown
دستورالعمل زیر را بر اساس سند مرجع `WEB_TO_NEXTJS_PLAYBOOK.md` (ویرایش ۴.۰ مبتنی بر پوشش ۱۰۰٪ اسکیل /reverse-engineer-anything) برای مهندسی معکوس کامل و بازنویسی به Next.js اجرا کن:

- **آدرس وب‌سایت (Target URL):** <آدرس_سایت> (مثال: https://app.example.com)
- **پوشه خروجی:** <مسیر_پوشه_مقصد> (مثال: /path/to/reconstructed_app)
- **فریمورک مقصد:** Next.js 15+ (App Router) + TypeScript + Tailwind CSS / Vanilla CSS

الزامات قطعی و غیرقابل مذاکره:
۱. رهیابی و استنتاج خودکار (Zero-Prompt Evidence Rule): هوش مصنوعی حق ندارد از کاربر سوال بپرسد؛ کلیه روت‌ها، معماری کلاینت/سرور، کامپوننت‌ها و قراردادهای API باید خودکار از سورس وب، DOM و ترافیک شبکه با متدولوژی REA استخراج شوند.
۲. کراول و کشف خودکار روت‌ها (Autonomous Crawl & Route Discovery): هوش مصنوعی موظف است تمام لینک‌ها، سورس‌مپ‌ها، و روت‌های کلاینت را به صورت خودکار کشف و ایندکس کند.
۳. استفاده الزامی از ارکان چندگانه REA: از رصد CDP، استخراج سورس با Wakaru، تحلیل ترافیک HAR، تا دیساسمبل WASM.
۴. ممیزی دارایی‌ها و کاتالوگ‌برداری دیسک: استخراج مستقیم تمامی فایل‌های SVG، آیکون‌ها، تصاویر، فونت‌های وب (WOFF2/TTF) و توکن‌های CSS از روی دیسک؛ ممنوعیت هرگونه حدس زدن نام فایل‌ها یا استفاده از مقادیر فرضی و Placeholder.
۵. پالایش کدهای شخص ثالث (Third-Party Vendor Pruning): اسکریپت‌های تحلیلی و ردیابی (GTM, Hotjar, Sentry, Meta Pixel) باید از پروژه تفکیک و حذف شوند، و کامپوننت‌های پایه UI به کتابخانه‌های استاندارد مدرن (مانند Radix UI / Shadcn) نگاشت گردند.
۶. برابری ۱ به ۱ صفحات و لاجیک: تک‌تک فرم‌ها، مدال‌ها، دراپ‌داون‌ها، تب‌ها و لاجیک‌های محاسباتی شناسایی‌شده باید عیناً در Next.js پیاده‌سازی شوند. هیچ صفحه، جدول، فیلد ورودی یا انیمیشنی نباید حذف یا خلاصه شود.
۷. سنجش رسمی پوشش بازسازی: ایجاد دفترچه تعهدات و ارزیابی پوشش کد با ابزارهای رهگیری REA (`parity_ledger.md`).
۸. گیت راستی‌آزمایی اجرایی: اجرای اجباری `npm run lint` (۰ خطا)، `npx tsc --noEmit` (بدون خطای تایپ)، و `npm run build` (موفقیت کامل بیلد پروداکشن Next.js).
```

---

## 🛠️ ماتریس معماری ارکان ۸‌گانه REA وب (Complete REA Web 8-Pillar Suite)

بر اساس مستندات رسمی اسکیل `/reverse-engineer-anything`، هوش مصنوعی موظف است از تمام ارکان ۸‌گانه ابزارهای REA متناسب با پشته وب استفاده نماید:

```mermaid
graph TD
    Target["🌐 Web Target URL"] --> P0["رکن ۰: کراول، رهیابی و کشف هدف (list_browser_targets, inspect_artifact)"]
    P0 --> P1["رکن ۱: مانیفست، هدرها و امنیت (PWA Manifest, Security Headers, Robots)"]
    P0 --> P2["رکن ۲: بازیابی سورس‌کد و سورس‌مپ‌ها (recover_javascript_sources, Wakaru)"]
    P0 --> P3["رکن ۳: کالبدشکافی DOM، رفتار و دسترس‌پذیری (capture_browser_scenario, Accessibility Tree)"]
    P0 --> P4["رکن ۴: سیستم طراحی، توکن‌ها و تایپوگرافی (CSS Variables, WOFF2 Fonts, SVG Catalog)"]
    P0 --> P5["رکن ۵: مهندسی معکوس ماژول‌های WASM (inspect_wasm_artifact, WABT/WAT)"]
    P0 --> P6["رکن ۶: کالبدشکافی ترافیک شبکه، وب‌سوکت و API (inspect_web_network_capture, HAR/SAZ)"]
    P0 --> P7["رکن ۷: همگام‌سازی استیت و حافظه محلی (LocalStorage, Cookies, State Store)"]
    P0 --> P8["رکن ۸: پالایش شخص ثالث، اتوماسیون تست و پوشش (Vendor Pruning, Coverage Ledger)"]
```

### رکن ۰: کراول، اینونتوری و رهیابی هدف (Crawl & Target Routing)
* **`list_browser_targets`**: شناسایی صفحات باز و پنجره‌های فعال مرورگر از طریق رابط loopback CDP.
* **استخراج نقشه سایت (Autonomous Sitemap Spidering)**: اسکن خودکار `robots.txt`، `sitemap.xml` و رهگیری کلیه تگ‌های `<a href="...">` درون DOM برای استخراج لیست قطعی روت‌ها.
* **کشف روت‌های کلاینت در باندل‌ها**: اسکن فایل‌های باندل برای استخراج ساختار Route Definitions (مانند React Router, Next Pages, TanStack Router).

### رکن ۱: کالبدشکافی مانیفست، متادیتا و هدرهای امنیتی (Manifest, SEO & Headers Audit)
* **استخراج PWA Manifest**: تحلیل `manifest.json` جهت استخراج `theme_color`, `background_color`, آیکون‌های اپلیکیشن، `display: standalone` و قابلیت‌های آفلاین.
* **تحلیل سئو و متادیتا**: استخراج تمامی تگ‌های OpenGraph (`og:*`)، توییتر کارت‌ها (`twitter:*`)، تگ‌های `canonical` و اسکیماهای ساختاریافته JSON-LD (`schema.org`).
* **ممیزی هدرهای امنیتی**: استخراج تنظیمات CORS، هدرهای Content Security Policy (CSP)، و کوکی‌های HttpOnly / SameSite.

### رکن ۲: بازیابی سورس‌کد و سورس‌مپ‌ها (Source Recovery & Source Maps)
* **`recover_javascript_sources`**: بازسازی سورس‌کد با ساختار تمیز از روی باندل‌های مینیفای‌شده کلاینت با موتور رسمی Wakaru در REA (بدون نیاز به اجرای کد).
* **استخراج Source Maps عمومی**: بررسی خودکار آدرس‌های `.js.map` و آنپک کردن ساختار دایرکتوری، نام فایل‌ها، متغیرها و کامپوننت‌های اصلی به صورت سورس تمیز TypeScript/JSX.
* **`analyze_javascript_application`**: تحلیل گراف وابستگی ماژول‌ها، کامپوننت‌های درونی و وابستگی‌های پکیج در حالت `detail: "summary"`.

### رکن ۳: کالبدشکافی DOM، رفتار تعاملی و دسترس‌پذیری (DOM & Interaction Topology)
* **`capture_browser_scenario`**: اجرای سناریوهای کاربری در مرورگر مستقل REA (کلیک روی تب‌ها، منوهای همبرگری، باز کردن مدال‌ها و پر کردن فرم‌ها) و استخراج درخت رندر و Accessibility Tree.
* **`inspect_web_event_listeners`**: کشف Event Listenerهای متصل به عناصر تعاملی (مثل `onClick`, `onSubmit`, `onScroll`) و پیوند آن‌ها به سورس‌کد جاوااسکریپت.
* **`capture_web_screenshot`**: تصویربرداری تفکیک‌شده در سه رزولوشن استاندارد (Mobile: 375px, Tablet: 768px, Desktop: 1440px) جهت تایید انطباق بصری ۱ به ۱.

### رکن ۴: استخراج سیستم طراحی، توکن‌ها و تایپوگرافی (Design Tokens & Typography)
* **استخراج CSS Variables و پالت تم**: کشف کلیه متغیرهای موجود در `:root` و اتریبیوت‌های `data-theme` (رنگ‌های پس‌زمینه، متن، Border، گرادیان‌ها، سایه‌ها).
* **کاتالوگ دارایی‌های تصویری و وکتورها**: دانلود مستقیم تمامی وکتورهای SVG اینلاین یا خارجی، آیکون‌ها و تصاویر، و ثبت آن‌ها در `assets_catalog.json`.
* **استخراج فونت‌های وب**: دانلود مستقیم فونت‌های اختصاصی (`.woff2`, `.ttf`) و استخراج مقادیر تایپوگرافی شامل وزن، اندازه، `letter-spacing` و `line-height`.

### رکن ۵: دیساسمبل ماژول‌های WebAssembly (`.wasm`) (Native WebAssembly Disassembly)
بسیاری از پلتفرم‌های پیشرفته (مثل Figma، موتورهای گرافیکی، ابزارهای رمزنگاری و پردازش تصویر) لاجیک محاسباتی خود را درون فایل‌های `.wasm` کامپایل می‌کنند:
* **`inspect_wasm_artifact`**: باز کردن فایل WASM با پشتیبانی WABT 1.0.42 و تولید کد متنی دقیق WebAssembly (WAT).
* **تحلیل اینترفیس و بایندینگ‌های جاوااسکریپت**: استخراج لیست توابع اکسپورت‌شده، حافظه مشترک (`WebAssembly.Memory`) و بایندینگ‌های کلاینت (JS Glue Code) جهت بازنویسی لاجیک معادل در TypeScript یا نگهداری به عنوان ماژول بهینه WASM در Next.js.

### رکن ۶: مهندسی معکوس ترافیک، وب‌سوکت و قراردادهای API (Network & Real-time Inspection)
* **`inspect_web_network_capture`**: کالبدشکافی ترافیک ضبط‌شده شبکه (فرمت‌های HAR و Fiddler `.saz`).
* **استخراج سطح API با `view: {kind: "api-surface"}`**: دسته‌بندی خودکار تمامی درخواست‌ها بر اساس متد (`GET`, `POST`, `PUT`, `DELETE`)، آدرس اندپوینت، پارامترهای کوئری و ساختار بدنه (JSON Payload).
* **شنود و دیکود پیام‌های WebSocket**: ردگیری فریم‌های زنده سوکت و استخراج مدل‌های ارتباط Real-time.

### رکن ۷: همگام‌سازی وضعیت و ذخیره‌سازی محلی (State & Storage Reconciliation)
* **`reconcile_javascript_runtime`**: تطبیق کدهای استاتیک با مقادیر جاری حافظه مرورگر در رانتایم.
* **کالبدشکافی Storage**: استخراج ساختار کلیدها و داده‌های موجود در `localStorage`, `sessionStorage`, `IndexedDB` و کوکی‌های مرورگر جهت پیاده‌سازی متناظر در لایه کلاینت فریمورک.
* **تشخیص معماری State Management**: شناسایی Zustand, Redux Toolkit, Jotai یا React Query/SWR از روی امضای اکشن‌ها و کش کلاینت.

### رکن ۸: پالایش شخص ثالث و سنجش پوشش بازسازی (Vendor Pruning & Coverage Ledger)
* **پالایش هوشمند کتابخانه‌های ردیابی و تبلیغاتی (Vendor Pruning)**: حذف قطعی اسکریپت‌های زائد (GTM, GA4, Hotjar, Sentry, Criteo, Clarity).
* **حسابداری ریاضی پوشش بازسازی**:
    * **`build_reconstruction_obligation_ledger`**: تشکیل جدول ماتریسی تعهدات بازسازی در قالب `docs/parity_ledger.md`.
    * **`evaluate_reconstruction_coverage`**: محاسبه درصد تطابق صفحات، فرم‌ها و قراردادهای API پیاده‌سازی‌شده در فریمورک Next.js در مقایسه با وب‌سایت اصلی.

---

## 🧬 گام صفر: رهیابی هدف و تشخیص خودکار DNA پشته وب (Target Routing & Fingerprinting)

طبق اصل اول اسکیل REA (**"Route the target first"**)، هوش مصنوعی ابتدا با تحلیل هدرهای پاسخ HTTP، ساختار HTML اولیه و اسکریپت‌های لودشده، فناوری اصلی وب‌سایت را شناسایی کرده و استراتژی بازنویسی را برمی‌گزیند:

| شاخص و امضای درون سورس وب / هدرها | پشته نرم‌افزاری تشخیص‌داده‌شده | استراتژی ابزاری REA | استراتژی مقصد در Next.js 15 |
| :--- | :--- | :--- | :--- |
| `__NEXT_DATA__`, `/_next/static/` | Next.js (Pages / App Router) | ابزارهای رکن ۱ و ۲ (تحلیل چانک‌های وب‌پک/توربوپک) | بازسازی مستقیم در Next.js 15 App Router با Server Components |
| `id="root"`, `window.__INITIAL_STATE__` | Single Page Application (React/Vite) | `analyze_javascript_application` و Wakaru | تبدیل ساختار SPA به معماری هیبریدی SSR + Client Components |
| `data-v-*`, `__NUXT__`, پکیج‌های Pinia/Vuex | Vue.js / Nuxt | ابزارهای رکن ۲ و استخراج روت‌های کلاینت | تبدیل روت‌ها و کامپوننت‌های SFC به فایل‌های TSX و هوک‌های React |
| `_app/immutable/`, نشانه‌های کامپایلر Svelte | Svelte / SvelteKit | استخراج DOM و تفکیک لاجیک ریداکس/استور | بازنویسی استیت‌های ریکتیو با React Hooks و Zustand |
| وجود فایل‌های `.wasm`, متد `WebAssembly.instantiate` | وب‌اپلیکیشن مبتنی بر WASM | ابزار رکن ۵ (`inspect_wasm_artifact`) | استخراج WAT و کامپایل مجدد ماژول یا بازنویسی در TypeScript |
| هدر `Upgrade: websocket`, اتصال دائمی `wss://` | سامانه معاملاتی / چت زنده | رکن ۶ (`inspect_web_network_capture`) | پیاده‌سازی هوک‌های پایدار سوکت و شبیه‌ساز داده آفلاین |

---

## 🔍 ماتریس استنتاج خودکار مبتنی بر شواهد وب (Autonomous Web-Evidence Inference Matrix)

> 🤖 **قانون استنتاج مستقل از ورودی کاربر (Zero-Prompt Evidence Rule):**  
> کاربر نباید هیچ نیازمندی یا ویژگی را دستی برای هوش مصنوعی توصیف کند. هوش مصنوعی موظف است در فاز کالبدشکافی، کلیه نیازمندی‌های معماری را صرفاً بر پایه **شواهد قطعی باینری و وب (Web Evidence)** کشف کرده و طبق جدول زیر قوانین اثباتی و نفی (YAGNI) را اعمال کند:

| شاخص و مدرک کشف‌شده درون وب‌سایت (Web Evidence) | محل کشف / ابزار REA | الزام فنی متناظر در Next.js (Derived Requirement) | قانون نفی در صورت عدم وجود مدرک (Negative Rule / YAGNI) |
| :--- | :--- | :--- | :--- |
| **تغییر تم تاریک/روشن (`data-theme`, `dark` class, `prefers-color-scheme`)** | استخراج CSS با REA یا تگ `html` | پیاده‌سازی تم سراسری با `next-themes` و کلاس‌های Tailwind Dark Mode | اگر سایت صرفاً دارای یک تم تک‌رنگ ثابت است، اکیداً پکیج یا کدهای تغییر تم اضافه نشود. |
| **داده‌های دارای رندر اولیه در HTML خام سرور** | بررسی سورس خام HTTP با `curl` یا REA | پیاده‌سازی به صورت Server Component در Next.js جهت سئو و سرعت لود بالا | اگر صفحه یک داشبورد کاملاً کلاینتی با لودینگ است، بی‌جهت ساختار پیچیده SSR به آن تحمیل نشود. |
| **فرم‌های چندمرحله‌ای با اعتبارسنجی پیچیده** | استخراج Event Listenerها و متدهای اعتبارسنجی | پیاده‌سازی با `react-hook-form` همراه با شِمای اعتبارسنجی `zod` بدون خلاصه کردن شروط | اگر فرم‌ها فقط چند فیلد ساده دارند، نیازی به کتابخانه‌های سنگین فرم نیست. |
| **توکن‌های احراز هویت در کوکی‌ها یا Storage** | بررسی هدر `Set-Cookie` یا کلیدهای `localStorage` | راه‌اندازی میدل‌ویر محافظت روت‌ها (`middleware.ts`) جهت مدیریت دسترسی صفحات داشبورد | اگر وب‌سایت فاقد بخش لاگین یا پنل کاربری است، فایل Middleware اضافه نشود. |
| **سیستم چندزبانه و دایرکشن RTL/LTR** | اتریبیوت `dir="rtl"` یا روت‌های `/fa/`, `/en/` | پیکربندی روتینگ بین‌المللی با Next.js i18n و فونت‌های سفارشی متناسب با زبان | اگر سایت تک‌زبانه است، از اضافه کردن پکیج‌های چندزبانه پرهیز شود. |
| **اسکرول بی‌نهایت یا صفحه‌بندی داینامیک** | لاگ درخواست‌های شبکه با پارامترهای `page`, `limit` | پیاده‌سازی `IntersectionObserver` یا `useInfiniteQuery` با اسکلتون‌های لودینگ | در صفحات دارای لیست‌های ثابت و محدود، از پیچیده‌سازی اسکرول پرهیز شود. |

---

## 🔄 چرخه حیات پیاده‌سازی ماژولار و فازبندی‌شده (Modular & Phased Execution Protocol)

> 🛑 **قانون حیاتی: ممنوعیت تولید یکباره (No All-In-One Generation)**  
> تولید یکباره پروژه‌های وب بزرگ منجر به خلاصه‌سازی، حذف جزئیات صفحات و ایجاد فایل‌های موقت (Stub) می‌شود.  
> **اجرای پروژه باید اجباراً در فازها و اسپرینت‌های زیر به صورت متوالی و مستقل انجام شود:**

### فاز ۰: کراول خودکار و استخراج نقشه کامل سایت (Autonomous Crawl & Route Discovery)
1. **اسپایدرینگ کامل روت‌ها:** اسکن سورس، تگ‌های ناوبری، فوتر و فایل‌های JS برای استخراج لیست تمام صفحات (مثلاً `/`, `/about`, `/pricing`, `/auth/login`, `/dashboard`).
2. **ثبت در دفترچه تعهدات (`parity_ledger.md`):** ایجاد فهرست تمام صفحات کشف‌شده به همراه عنوان، نوع رندر (SSR یا CSR) و وضعیت پیاده‌سازی.

### فاز ۱: ممیزی سئو، مانیفست و متادیتا (SEO & Metadata Layer)
1. **تگ‌های سراسری:** ساخت `app/layout.tsx` شامل متادیتای سئو، تگ‌های Favicon، فونت‌ها و اسکریپت‌های ضروری.
2. **تولید فایل‌های استاندارد وب:** ایجاد خودکار `robots.ts`, `sitemap.ts` و `manifest.json` هماهنگ با ساختار اصلی سایت.

### فاز ۲: استخراج دارایی‌ها، فونت‌ها و سیستم طراحی (Assets, Fonts & Design Tokens)
> ⚠️ **خط قرمز:** حدس زدن فونت‌ها، رنگ‌ها یا استفاده از تصاویر Placeholder خاکستری اکیداً ممنوع است.

1. **دانلود تمامی دارایی‌های استاتیک:** انتقال مستقیم لوگوها، تصاویر، وکتورهای SVG و فونت‌های وب (`.woff2`) به پوشه `public/`.
2. **ایجاد کاتالوگ دارایی‌ها (`assets_catalog.json`):** ثبت لیست تمام فایل‌های دانلودشده روی دیسک.
3. **پیکربندی سیستم طراحی:** تنظیم متغیرهای CSS و پیکربندی `tailwind.config.ts` بر اساس پالت رنگی و تایپوگرافی استخراج‌شده.

### فاز ۳: لایه زیرساخت، شبکه و شبیه‌ساز آفلاین (Core Infrastructure & Mock Engine)
1. **تولید تایپ‌های TypeScript:** استخراج اینترفیس‌های داده از قراردادهای شبکه در `src/types/`.
2. **کلاینت شبکه و شبیه‌ساز آفلاین:** راه‌اندازی کلاینت Fetch/Axios متمرکز با پشتیبانی از داده‌های شبیه‌سازی‌شده (Mock Data استخراج‌شده از ترافیک واقعی)، به گونه‌ای که پروژه بدون اینترنت یا در غیاب سرور اصلی ۱۰۰٪ کار کند.
3. **کامپوننت‌های پایه رابط کاربری (Atomic UI Components):** ایجاد دکمه‌ها، ورودی‌ها، مدال‌ها، کارت‌ها و تولتیپ‌ها در `src/components/ui/` با استفاده از کامپوننت‌های دسترس‌پذیر استاندارد (Radix UI / Shadcn).

### فاز ۴: اسپرینت‌های صفحه‌به‌صفحه (Page-by-Page Feature Sprints)
در این فاز، هوش مصنوعی صفحات شناسایی‌شده در `parity_ledger.md` را **یکی پس از دیگری** پیاده‌سازی می‌کند:

#### چرخه اجرای هر اسپرینت صفحه:
1. **گام ساختار صفحه (Page Shell):** تعریف روت در ساختار App Router (مانند `app/dashboard/page.tsx`).
2. **گام واکشی داده (Data Fetching):** پیاده‌سازی رندر سرور یا کلاینت با تایپ‌های امن.
3. **گام طراحی و تعامل (Presentation & Interaction):** چیدمان کامپوننت‌ها، اتصال به تصاویر واقعی دیسک، هندل کردن استیت‌ها، منوها و اعتبارسنجی فرم‌ها.
4. **گام تایید صفحه:** تست رندر بدون ارور و درج علامت تکمیل (Checkmark) در سند `parity_ledger.md`.

### فاز ۵: معماری تمیز سورس پروژه Next.js (App Router Architecture Blueprint)
پروژه بازنویسی‌شده در پوشه `<app_name>_web/` طبق ساختار استاندارد صنعتی زیر سازماندهی می‌شود:

```text
reconstructed_web_app/
├── app/                        # مسیرهای Next.js App Router
│   ├── layout.tsx              # لایوت ریشه، فونت‌ها و تم سراسری
│   ├── page.tsx                # صفحه فرود (Landing Page)
│   ├── (auth)/                 # گروه‌بندی صفحات ورود و ثبت‌نام
│   │   ├── login/page.tsx
│   │   └── register/page.tsx
│   ├── dashboard/              # پنل کاربری و صفحات داخلی
│   ├── robots.ts               # فایل سئو robots.txt
│   └── sitemap.ts              # فایل سئو sitemap.xml
├── src/
│   ├── components/
│   │   ├── ui/                 # کامپوننت‌های اتمیک پایه (Button, Input, Modal, Dropdown)
│   │   └── layout/             # کامپوننت‌های ساختاری (Header, Footer, Sidebar, MobileNav)
│   ├── lib/                    # ابزارها، کلاینت شبکه، Mock Engine و توابع کمکی
│   ├── types/                  # تایپ‌ها و اینترفیس‌های استخراج‌شده TypeScript
│   └── styles/                 # استایل‌های سراسری و CSS Variables
├── public/                     # دارایی‌های استاتیک واقعی استخراج‌شده (SVG, Images, WOFF2)
├── docs/                       # مستندات رسمی مهندسی معکوس
│   ├── web_reverse_engineering_report.md
│   ├── api_contracts.json      # قراردادهای کشف‌شده API
│   └── parity_ledger.md        # ماتریس تعهدات بازسازی و پوشش صفحات
├── tailwind.config.ts          # تنظیمات تم و توکن‌های طراحی
├── tsconfig.json               # تنظیمات تایپ‌اسکریپت با Strict Mode
└── package.json
```

### فاز ۶: گیت‌های راستی‌آزمایی اجرایی و تست رانتایم (Runtime Verification Gates)
> 🛑 **پروژه تنها زمانی تایید و نهایی تلقی می‌شود که آزمون‌های اجرایی زیر بدون خطا پاس شوند:**

1. **گیت اعتبارسنجی تایپ‌ها (TypeCheck Gate):**
   ```bash
   npx tsc --noEmit
   ```
   * خروجی باید کاملاً بدون خطای تایپینگ باشد.

2. **گیت تحلیل ایستای کد (Lint Gate):**
   ```bash
   npm run lint
   ```
   * خروجی باید بدون ارورهای مسدودکننده (0 Errors) باشد.

3. **گیت کامپایل بیلد پروداکشن (Next.js Build Gate):**
   ```bash
   npm run build
   ```
   * فرآیند باید با خروجی Exit Code 0 و ایجاد بیلد بهینه به پایان برسد.

---

## ⚖️ قانون سه‌گانه شواهد در گزارش‌ها (Tripartite Evidence Rule)

بر اساس استاندارد مهندسی معکوس REA، هوش مصنوعی در کلیه گزارش‌های کالبدشکافی وب باید ۳ لایه زیر را از یکدیگر تفکیک کند:
1. **مشاهدات قطعی (Direct Observations):** فکت‌های عینی وب (نام روت‌ها، فایل‌های CSS، فونت‌ها و وکتورهای دانلودشده، ترافیک HAR).
2. **استنتاجهای معماری (Architectural Inferences):** تصمیمات مهندسی بر پایه شواهد (مثلاً استفاده از Server Components برای سئو، نیاز به Zod برای فرم‌ها).
3. **مجهولات و مرزهای سرور (Unknowns & Server Boundaries):** منطق‌هایی که در بک‌اند سرور پردازش می‌شوند و کدهای آن در سمت مرورگر وجود ندارد؛ این بخش‌ها با صراحت مستند شده و با شبیه‌ساز (Mock Engine) پوشش داده می‌شوند.

---

## 📑 خروجی‌های الزامی در پوشه مستندات (`docs/`)

1. **`docs/<app_name>_web_reverse_engineering_report.md`:**
   * گزارش جامع کالبدشکافی ساختار وب‌سایت با ابزارهای REA.
2. **`docs/<app_name>_parity_ledger.md` (جدول انطباق ۱ به ۱ صفحات و کامپوننت‌ها):**
   * ماتریس تعهدات بازسازی که تک‌تک روت‌ها، فرم‌ها و وضعیت پیاده‌سازی آن‌ها را نگاشت می‌کند.
3. **`docs/<app_name>_assets_catalog.json`:**
   * لیست قطعی تمام دارایی‌های چندرسانه‌ای دانلودشده روی دیسک.
4. **`docs/<app_name>_api_contracts.json`:**
   * مستندات مدل‌های درخواست و پاسخ کشف‌شده از ترافیک شبکه.

---

## ⚖️ ضمانت‌های ضدتقلب (Strict Anti-Shortcut Rules)

1. **ممنوعیت کامل کامپوننت‌های ماک و خالی (No Placeholder Screens):** تمامی صفحات باید دارای فرم‌ها، نمودارها، منوها و جداول تعاملی کامل باشند؛ نوشتن متن‌های تستی مانند `"در حال ساخت"` یا `"صفحه تستی"` اکیداً ممنوع است.
2. **برابری کامل صفحات و امکانات (Feature Parity):** اگر وب‌سایتی دارای ۲۰ صفحه است، تمام ۲۰ صفحه باید در `parity_ledger.md` ثبت و پیاده‌سازی گردند.
3. **اعتبارسنجی تمام‌عیار فرم‌ها (Form Integrity):** تمامی فیلدهای ورودی باید دارای اعتبارسنجی و خطاهای مناسب کاربری باشند.
4. **ممنوعیت استایل‌های حدسی یا هاردکدشده:** رنگ‌ها، فاصله‌ها و فونت‌ها باید دقیقاً از متغیرهای استخراج‌شده CSS و پالت اصلی بارگذاری شوند.

---

## 📚 نگاشت کامل اسناد راهنمای مرجع REA (REA Reference Guides Integration)

این سند فرآیند مهندسی معکوس و بازسازی وب را مستقیماً به **تمامی راهنماهای رسمی اسکیل `/reverse-engineer-anything`** متصل کرده است:

| نام سند راهنمای مرجع در REA | پوشش در این پلی‌بوک و کاربرد عملیاتی | ابزارها و ماژول‌های متناظر |
| :--- | :--- | :--- |
| **`SKILL.md` (هسته اسکیل)** | رهیابی گام صفر، اصل شواهد قطعی، رویکرد اولویت خلاصه (Summary-First) و تفکیک سه‌گانه شواهد | `list_browser_targets`, `open_binary`, `inspect_analysis_view` |
| **`references/javascript-applications.md`** | تحلیل گراف ماژول‌ها، De-bundling کدهای کلاینت، ردیابی ایمپورت‌ها و کشف روت‌های وب | `analyze_javascript_application`, `recover_javascript_sources`, `trace_application_feature` |
| **`references/runtime-observation.md`** | رصد پویا از طریق Chrome DevTools Protocol (CDP)، اجرای سناریوهای کاربری و تحلیل فریم‌های HAR/SAZ | `capture_browser_scenario`, `observe_web_session`, `inspect_web_event_listeners`, `inspect_web_network_capture`, `capture_web_screenshot` |
| **`references/evidence-workflows.md`** | تشکیل ماتریس تعهدات بازسازی، استخراج API Surface از HAR و ثبت و پیگیری مجهولات | `build_reconstruction_obligation_ledger`, `evaluate_reconstruction_coverage`, `record_unknown`, `list_unknowns` |
| **`docs/wasm-artifacts.md`** | کالبدشکافی باینری‌های WebAssembly و بازگردانی کد اسمبلی متنی (WAT) | `inspect_wasm_artifact` با پشتیبانی ابزار WABT 1.0.42 |
| **`references/connection-and-recovery.md`** | پروتکل حل خطاها و نردبان بازیابی ابزارها در صورت قطعی یا غیاب سرور MCP | لدر بازیابی محیطی، دستورات `rea doctor` و فالبک به ابزارهای خط فرمان |

---

## 🛠️ پروتکل نردبان بازیابی و فالبک ابزاری (Tool Fallback & Recovery Ladder)

در صورتی که در سیستم میزبان سرور REA MCP به دلیل متغیر محیطی در دسترس نباشد، فرآیند هرگز متوقف نمی‌شود و هوش مصنوعی موظف است طبق **نردبان بازیابی رسمی REA** عمل کند:

```mermaid
graph TD
    A["فراخوانی ابزار سرور REA MCP"] --> B{"آیا ابزار بدون خطا اجرا شد؟"}
    B -- بله --> C["تحلیل خروجی استاندارد Evidence"]
    B -- خیر / Provider Unavailable --> D["گام ۱: عیب‌یابی با دستور npx -y rea-agents@6.8.0 doctor"]
    D --> E{"آیا امکان راه‌اندازی سریع وجود دارد؟"}
    E -- بله --> F["ثبت متغیرها یا راه‌اندازی سرور MCP"]
    E -- خیر --> G["گام ۲: اجرای پروتکل خط فرمان جایگزین (CLI Fallback Engine)"]
    G --> H["آنپک کردن سورس‌مپ‌ها با npx source-map-unpack"]
    G --> I["کدزدایی باندل‌های مینیفای‌شده با npx wakaru unminify"]
    G --> J["تحلیل و فیلتر فایل‌های HAR با ابزارهای استاندارد Node / jq"]
    H & I & J --> K["ایجاد مستندات و بازنویسی Next.js بدون اتکا به فرض و گمان"]
```

1. **سطح اول (Native REA MCP):** تلاش اولیه برای استفاده از ابزارهای بومی رجیسترشده در سرور MCP (`capture_browser_scenario`, `analyze_javascript_application`).
2. **سطح دوم (CLI Recovery):** در صورت بروز `provider_unavailable`، اجرای ابزارهای رسمی خط فرمان REA با فرمت:
   ```bash
   npx -y rea-agents@6.8.0 analyze-javascript-application /path/to/web_assets --json
   ```
3. **سطح سوم (Local Web Toolchain Fallback):** استفاده از ابزارهای استاندارد اکوسیستم وب (`curl`, `npx wakaru unminify`, `source-map-unpack`, `puppeteer`, `jq`) جهت استخراج شواهد قطعی ۱۰۰٪ یکسان، و برچسب‌گذاری دقیق منبع شواهد در گزارش کالبدشکافی طبق قانون سه‌گانه REA.
