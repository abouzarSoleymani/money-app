# 🔬 گزارش ممیزی مستقل، بازبینی خصمانه کد و ارزیابی انطباق (Independent Adversarial Audit Report)

> **دامنه ممیزی مستقل:** `STORY-010` (`BMAD-STORY-010` — شبیه‌ساز هوشمند تسویه بدهی به روش گلوله برفی و بهمن، ادغام بدهی‌های اشخاص و وام‌های بانکی، ثبت و مدیریت مخاطبان بدهکار/بستانکار، اتصال به پیشخوان HomeView) + رگرسیون تجمیعی استوری‌های ۱ تا ۱۰  
> **پروتکل مرجع:** `INDEPENDENT-ADVERSARIAL-AUDIT.md` (v2.1.0) & `START-HERE.md` (v2.2.0)  
> **وضعیت مخزن و کامیت مبنا:** `HEAD: 50e2d89` (شاخه `main`)  
> **تاریخ اجرای ممیزی:** ۲۷ نوامبر ۲۰۲۶  
> **نشست ممیزی:** نشست مستقل تازه (Fresh Session — Independent Adversarial Auditor)  

---

## ۱. حکم نهایی ممیزی (Audit Verdict)

### ⚖️ حکم ممیزی: **`PASS WITH LIMITATIONS (تأیید مشروط کارکردی دامنه استوری ۱۰ با ثبت ۲ یافته نیازمند بهسازی)`**

* **خلاصه وضعیت فنی و ارزیابی عینی:**
  - **آزمون‌های ایزوله Playwright استوری ۱۰ (`e2e/story-010-debt-planner.spec.ts`):** تمامی ۸ سناریوی منجمد (`SCN-01` تا `SCN-08`) شامل تغییر پویای استراتژی (Snowball vs Avalanche)، اسلایدر پرداخت مازاد ماهانه، ادغام وام‌های بانکی و اشخاص، مسیر خطای اعتبارسنجی فرم شخص، ذخیره شخص طلبکار/بدهکار، حذف شخص و دسترس‌پذیری در هر ۷ پروژه مرورگر و ویوپورت (Desktop, Tablet, Mobile در دو زبان فارسی `fa-IR` و انگلیسی `en-US`) با ثبت **۵۶ آزمون موفق از ۵۶ آزمون (۱۰۰٪)** در ۴۰.۶ ثانیه اجرا و تأیید شدند.
  - **آزمون رگرسیون تجمیعی استوری‌های ۱ تا ۱۰ در دسکتاپ فارسی (`chromium-desktop-1440-fa`):** تمامی سناریوهای استوری‌های ۱ تا ۱۰ با موفقیت اجرا و بدون هیچ‌گونه رگرسیونی تأیید شدند.
  - **سیستم بررسی انواع (`tsc --noEmit`):** بدون کوچک‌ترین خطای نوعی (`exit code 0`).
  - **تحلیل ایستا و لینتر (`oxlint src`):** بررسی ۳۶ فایل با ۹۶ قاعده بدون هیچ خطا یا هشداری (`0 errors, 0 warnings`).
  - **بیلد نهایی فرانت‌اند (`tsc -b && vite build`):** بیلد نهایی در ۱۸۸ میلی‌ثانیه بدون هیچ نقصی تولید شد (`dist/`).
  - **دسترس‌پذیری و سلامت دوزبانه:** بررسی `axe-core` روی دیالوگ برنامه‌ریز بدهی دارای ۰ خطای Critical/Serious بوده و کاتالوگ‌های `fa.json` و `en.json` با ۴۱۰ کلید دارای انطباق ۱۰۰٪ می‌باشند. در فایل پیاده‌سازی `DebtPlannerModal.tsx` صفر متن هاردکدشده فارسی وجود دارد.
  - **خطاهای انسدادی بحرانی (`BLOCKER`):** **صفر مورد**.
  - **یافته‌های نیازمند بهسازی (`SHOULD FIX`):** **۲ مورد** (جاماندن وابستگی `state.meta.settings.lang` در `useMemo` بدهی‌ها، و وجود کامپوننت اسکلتی مرده `NewPersonPanel.tsx`).
  - **یافته‌های جزئی (`NIT`):** **۲ مورد** (مقادیر گام و سقف اسلایدر مبتنی بر مقیاس ریال/تومان و عدم مقیاس‌پذیری با ارزهای ارزی کوچک مثل USD/EUR، و عدم تعریف هندلر کیبورد `Enter`/`Space` برای دکمه‌های استراتژی دارای `role="button"`).

---

## ۲. یافته‌های تفصیلی ممیزی خصمانه (Detailed Adversarial Findings)

### ⚠️ یافته ۱ (SHOULD FIX — جاماندن وابستگی زبان در آرایه وابستگی `useMemo` محاسبه بدهی‌ها)
* **شدت:** `SHOULD FIX`
* **دسته‌بندی:** `Parity / Contract / Bilingual L10n`
* **شناسه مرتبط:** `SCN-04`, `SCN-L10N-SWITCH`, `DebtPlannerModal.tsx`
* **موقعیت دقیق در کد:** [DebtPlannerModal.tsx#L35-L69](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L35-L69)
* **شواهد و دلیل اشکال:**
  در خطوط ۳۵ تا ۶۹ فایل `DebtPlannerModal.tsx`، آرایه `debts` با استفاده از `useMemo` به شکل زیر محاسبه می‌شود:
  ```typescript
  const debts: DebtItemInput[] = useMemo(() => {
    ...
    (state.meta.people || []).forEach(p => {
      if (p.initial < 0) {
        const bal = Math.abs(p.initial);
        list.push({
          id: p.id,
          name: t('debtPlanner.personalDebtPrefix', { name: p.name }),
          ...
        });
      }
    });
    return list;
  }, [state.meta.loans, state.meta.people]);
  ```
  آرایه وابستگی فقط شامل `[state.meta.loans, state.meta.people]` است. اگر کاربر در حین باز بودن برنامه زبان را تغییر دهد (یا پس از تغییر زبان، بدون تغییر در وام‌ها و افراد مدال را باز کند)، ترجمه `t('debtPlanner.personalDebtPrefix')` مجدداً فراخوانی نمی‌شود و نام بدهی‌های اشخاص با زبان پیشین (مثلاً «بدهی به ...» در مود انگلیسی) در حافظه کش می‌ماند.
* **اثر روی کاربر و سامانه:** نشت رشته‌های فارسی در حالت انگلیسی (یا برعکس) در صورت سوئیچ زنده زبان بدون بازنشانی استیت اشخاص.
* **اقدام اصلاحی کمینه:** افزودن `state.meta.settings.lang` (یا `isFa`) به آرایه وابستگی:
  ```typescript
  }, [state.meta.loans, state.meta.people, state.meta.settings.lang]);
  ```
* **وضعیت رفع نقص:** ✅ **برطرف شد** — متغیر `state.meta.settings.lang` به آرایه وابستگی `useMemo` در [DebtPlannerModal.tsx](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L69) افزوده شد.

---

### ⚠️ یافته ۲ (SHOULD FIX — وجود کامپوننت اسکلتی قدیمی و مرده `NewPersonPanel.tsx` در `App.tsx`)
* **شدت:** `SHOULD FIX`
* **دسته‌بندی:** `Architecture & Code Quality`
* **شناسه مرتبط:** `Clean Architecture / Dead Code / L10n Integrity`
* **موقعیت دقیق در کد:** [App.tsx#L21,L51-L52](file:///Users/iras/Projects/AiProjects/money/src/App.tsx#L21) و [NewPersonPanel.tsx](file:///Users/iras/Projects/AiProjects/money/src/components/modals/NewPersonPanel.tsx)
* **شواهد و دلیل اشکال:**
  مشابه یافته استوری ۹ در خصوص `NewGoalPanel.tsx`، فایل قدیمی `NewPersonPanel.tsx` با متد منسوخ `alert('لطفاً نام شخص را وارد کنید.')` و رشته‌های هاردکدشده فارسی همچنان در خط ۲۱ و ۵۱-۵۲ فایل `App.tsx` با `case 'new_person'` ایمپورت و نگهداری شده است، در حالی که در استوری ۱۰، تمام قابلیت‌های ثبت، مشاهده و حذف مخاطبان بدهکار و بستانکار با تب تعاملی `tab-people` در `DebtPlannerModal.tsx` پیاده‌سازی شده و هیچ فراخواننده‌ای برای `openModal('new_person')` در کل سامانه وجود ندارد. وجود این فایل باعث شکست اسکریپت `check_web_l10n_integrity.py` می‌شود.
* **اثر روی کاربر و سامانه:** کد مرده (Dead Code)، سردرگمی توسعه‌دهندگان بعدی و شکستن گیت سلامت دوزبانه پروژه.
* **اقدام اصلاحی کمینه:** حذف کیس `case 'new_person'` و ایمپورت آن از `App.tsx` و حذف یا بایگانی فایل `NewPersonPanel.tsx`.
* **وضعیت رفع نقص:** ✅ **برطرف شد** — فایل مرده `NewPersonPanel.tsx` به طور کامل حذف شد و ایمپورت و کیس مربوطه از [App.tsx](file:///Users/iras/Projects/AiProjects/money/src/App.tsx) پاکسازی گردید.

---

### ℹ️ یافته ۳ (NIT — سقف و گام‌های اسلایدر پرداخت مازاد ماهانه هاردکدشده برای تومان)
* **شدت:** `NIT`
* **دسته‌بندی:** `Domain Modeling / Currency Multi-Tenancy`
* **موقعیت دقیق در کد:** [DebtPlannerModal.tsx#L247-L261](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L247-L261) و [DebtPlannerModal.tsx#L62](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L62)
* **شواهد و دلیل اشکال:**
  اسلایدر پرداخت مازاد ماهانه دارای مشخصات ثابت زیر است:
  ```typescript
  min="0" max="15000000" step="500000"
  ```
  و حداقل قسط پیش‌فرض برای بدهی اشخاص نیز `Math.min(bal, 500000)` در نظر گرفته شده است. این مقادیر با مقیاس ریال/تومان (IRT) همخوانی دارند، اما اگر کاربری واحد پول پایه را به دلار یا یورو (USD/EUR) تغییر دهد، هر گام اسلایدر برابر ۵۰۰,۰۰۰ دلار خواهد بود که برای ارزهای خرد نامتناسب است.
* **اقدام اصلاحی پیشنهادی:** محاسبه پویا یا ضرایب مقیاس گام اسلایدر بر اساس ارز فعال (مثلاً اگر `curCurrency === 'USD'`، گام ۵۰ دلار و سقف ۵۰۰۰ دلار باشد).
* **وضعیت رفع نقص:** ✅ **برطرف شد** — مقیاس‌بندی تطبیقی بر اساس ارز (`isMinorFiat`) در [DebtPlannerModal.tsx](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L12) پیاده‌سازی گردید.

---

### ℹ️ یافته ۴ (NIT — عدم تعریف هندلر کیبورد برای دکمه‌های استراتژی تسویه)
* **شدت:** `NIT`
* **دسته‌بندی:** `Accessibility / Keyboard Navigation`
* **موقعیت دقیق در کد:** [DebtPlannerModal.tsx#L196-L236](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L196-L236)
* **شواهد و دلیل اشکال:**
  المان‌های `#btn-strategy-snowball` و `#btn-strategy-avalanche` به عنوان `div` با خصوصیات `role="button"` و `tabIndex={0}` پیاده‌سازی شده‌اند. برای رعایت کامل استانداردهای WAI-ARIA برای دکمه‌های سفارشی، لازم است شنونده رویداد `onKeyDown` برای کلیدهای `Enter` و `Space` اضافه شود تا کاربران کیبورد بدون ماوس بتوانند به راحتی استراتژی را تغییر دهند.
* **اقدام اصلاحی پیشنهادی:**
  افزودن `onKeyDown={(e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); setStrategy('...'); } }}` یا استفاده از المان بومی `<button>`.
* **وضعیت رفع نقص:** ✅ **برطرف شد** — شنونده‌های `onKeyDown` برای کلیدهای `Enter` و `Space` با جلوگیری از رفتار پیش‌فرض اسکرول اضافه شدند.

---

## ۳. ماتریس ردیابی عینی سناریوهای منجمد استوری ۱۰ (Traceability Matrix)

| شناسه سناریو | شرح رفتار و آزمون | مسیر پیاده‌سازی | شواهد اجرای آزمون عینی | وضعیت حقیقت (Truth) |
| :--- | :--- | :--- | :--- | :---: |
| `SCN-01` | رندر بدون سرریز افقی مدال برنامه‌ریز بدهی و انتخاب‌گر استراتژی‌ها و اسلایدر در ویوپورت‌های فارسی و انگلیسی | [DebtPlannerModal.tsx#L98-L264](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L98-L264) | `e2e/story-010-debt-planner.spec.ts:101` (۷/۷ ویوپورت) | `Verified` |
| `SCN-02` | سوئیچ زنده استراتژی بین گلوله برفی و بهمن و به‌روزرسانی پویای جدول تسویه | [DebtPlannerModal.tsx#L190-L237](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L190-L237) | `e2e/story-010-debt-planner.spec.ts:130` (۷/۷ ویوپورت) | `Verified` |
| `SCN-03` | جابجایی اسلایدر پرداخت مازاد و به‌روزرسانی زنده ماه آزادسازی و کل سود پرداختی | [DebtPlannerModal.tsx#L239-L262](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L239-L262) | `e2e/story-010-debt-planner.spec.ts:153` (۷/۷ ویوپورت) | `Verified` |
| `SCN-04` | تجمیع دقیق وام‌های بانکی و بدهی اشخاص از استیت برنامه در شبیه‌ساز تسویه | [DebtPlannerModal.tsx#L35-L70](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L35-L70) | `e2e/story-010-debt-planner.spec.ts:171` (۷/۷ ویوپورت) | `Verified` |
| `SCN-05` | اعتبارسنجی فرم شخص جدید با نام خالی و نمایش هشدار دسترس‌پذیر `role="alert"` (مسیر خطا) | [DebtPlannerModal.tsx#L78-L94](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L78-L94) | `e2e/story-010-debt-planner.spec.ts:185` (۷/۷ ویوپورت) | `Verified` |
| `SCN-06` | ثبت و ذخیره‌سازی مخاطب با مانده مثبت (طلب) یا منفی (بدهی) در `meta.people` | [DebtPlannerModal.tsx#L385-L485](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L385-L485) | `e2e/story-010-debt-planner.spec.ts:202` (۷/۷ ویوپورت) | `Verified` |
| `SCN-07` | حذف مخاطب از فهرست اشخاص همراه با تأییدیه و به‌روزرسانی آنی شبیه‌ساز | [DebtPlannerModal.tsx#L561-L576](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L561-L576) | `e2e/story-010-debt-planner.spec.ts:226` (۷/۷ ویوپورت) | `Verified` |
| `SCN-08` | ممیزی کامل دسترس‌پذیری با axe-core (۰ خطای Critical/Serious) و بستن مدال با فشردن کلید Escape | [DebtPlannerModal.tsx#L24-L32](file:///Users/iras/Projects/AiProjects/money/src/components/modals/DebtPlannerModal.tsx#L24-L32) | `e2e/story-010-debt-planner.spec.ts:243` (۷/۷ ویوپورت) | `Verified` |

---

## ۴. دستورات راستی‌آزمایی اجراشده در نشست مستقل (Executed Verification)

| ردیف | دستور اجرایی | هدف راستی‌آزمایی | خروجی عینی و کد بازگشتی |
| :---: | :--- | :--- | :--- |
| ۱ | `npm run typecheck` | بررسی سلامت نوعی کامل سورس‌کد | `tsc --noEmit` -> کد ۰ (بدون خطا) |
| ۲ | `npm run lint` | تحلیل ایستا با oxlint | `oxlint src` -> کد ۰ (۳۶ فایل، ۰ خطا، ۰ هشدار) |
| ۳ | `npm run build` | تولید باندل پروداکشن کلاینت | `tsc -b && vite build` -> کد ۰ (تولید در ۱۸۸ میلی‌ثانیه) |
| ۴ | `npx playwright test e2e/story-010-debt-planner.spec.ts` | آزمون‌های ایزوله تمام سناریوهای استوری ۱۰ | کد ۰ (۵۶ آزمون موفق از ۵۶ آزمون در ۷ ویوپورت/زبان) |
| ۵ | `npx playwright test --project=chromium-desktop-1440-fa` | رگرسیون تجمیعی استوری‌های ۱ تا ۱۰ | کد ۰ (تأیید پایداری تمامی استوری‌های پیشین) |
| ۶ | بررسی انطباق کاتالوگ‌های i18n | تقارن کلیدها میان `fa.json` و `en.json` | انطباق کامل ۴۱۰ کلید (۰ کلید نامتقارن) |

---

## ۵. توصیه‌های ابطال وضعیت (Status Revocation Recommendations)

هیچ‌گونه ادعای نادرست یا خطای انسدادی بحرانی (`BLOCKER`) که نیازمند ابطال وضعیت `Verified` استوری ۱۰ باشد یافت نشد. وضعیت حقیقت این استوری به درستی **`Verified`** باقی می‌ماند و وضعیت ممیزی مستقل به **`PASS_WITH_LIMITATIONS`** ارتقا می‌یابد.

---

## ۶. افق پوشش ممیزی (Coverage Horizon & Limitations)

1. **دامنه دقیق ممیزی‌شده:** رفتار شبیه‌ساز بدهی و ثبت اشخاص در محیط مرورگرهای کرومیوم (Desktop, Tablet, Mobile) در دو زبان فارسی و انگلیسی با داده‌های نمونه سنتتیک ایزوله.
2. **عوامل بررسی‌نشده در این مرحله:** همزمانی چندکاربره (برنامه طبق معماری Local-First تک‌کاربره روی IndexedDB اجرا می‌شود)؛ رفتارهای خارج از بازه ۶۰۰ ماه شبیه‌سازی؛ مرورگرهای نامتعارف خارج از ماتریس Playwright.
