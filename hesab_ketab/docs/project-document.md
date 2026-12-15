# سند جامع توسعه اپلیکیشن موبایل «حساب کتاب» (HesabKetab — Flutter)

> **پروژه:** HesabKetab Mobile Fintech App (`hesab_ketab/`)  
> **پلتفرم:** Flutter / Dart (`sdk: ^3.13.5`) — Offline-First, Multi-Book, Bilingual (`fa`/`en`)  
> **روش توسعه:** BMAD + Stitch UI/UX Specs + Parity Reference Contracts  
> **وضعیت فنی فعلی:** هر ۱۳ اپیک پیاده‌سازی شده (`sprint-status.yaml`) | `flutter analyze`: بدون خطا | `flutter test`: ۴۱/۴۱ تست پاس‌شده

---

## ۱. خلاصه اجرایی و هویت محصول

**«حساب کتاب» (HesabKetab)** یک اپلیکیشن مدیریت مالی شخصی و حسابداری **۱۰۰٪ آفلاین و محلی (Local-First)** است که برای کاربران فارسی‌زبان (با پشتیبانی کامل دوزبانه فارسی/انگلیسی و تقویم جلالی/میلادی) طراحی شده است.

### اصول کلیدی محصول
- **حریم خصوصی و استقلال کامل داده:** بدون ردیابی سروری؛ تمام داده‌های مالی به‌صورت محلی در `SharedPreferences` (کلید `hesabketab.v1`) و بر اساس دفتر مالی فعال (`bookId`) ایزوله و ذخیره می‌شوند.
- **منطق واقعی بدون داده ساختگی (Zero-Mock Policy):** تمام فرمول‌ها، نرخ سود ضمنی وام، شبیه‌سازی تسویه بدهی، تقویم نجومی و رمزنگاری بکاپ با منطق واقعی کار می‌کنند.
- **معماری چنددفتری (Multi-Book Isolation):** تفکیک کامل حساب‌ها، تراکنش‌ها، دارایی‌ها، اهداف، وام‌ها و اشخاص بین دفاتر مختلف (مثلاً «حساب شخصی» و «دفتر کاری»).
- **تجربه کاربری موبایل‌محور:** ناوبری ۴ تبی + دکمه شناور مرکزی (`+`)، فرم‌های `BottomSheet`، کی‌پد اختصاصی لمسی پین، و جداکننده سه‌رقمی زنده ارقام حین تایپ.

---

## ۲. نقشه پوشه یکپارچه مستندات (`hesab_ketab/docs/`)

تمام اسناد برنامه‌ریزی، پیاده‌سازی، پرامپت‌های Stitch، قراردادهای پایه و فایل‌های طراحی بصری در این پوشه تجمیع شده‌اند:

| بخش | مسیر | محتوا و کاربرد |
| :--- | :--- | :--- |
| **سند جامع توسعه** | [`project-document.md`](./project-document.md) | مرجع اصلی معماری، ساختار کد، موتورها، اسکرین‌ها و وضعیت پروژه |
| **برنامه‌ریزی (Planning)** | [`planning/`](./planning/) | [prd.md](./planning/prd.md)، [architecture.md](./planning/architecture.md)، [ux-design.md](./planning/ux-design.md)، [epics-and-stories.md](./planning/epics-and-stories.md) |
| **اجرا و ممیزی (Implementation)** | [`implementation/`](./implementation/) | [sprint-status.yaml](./implementation/sprint-status.yaml)، [walkthrough.md](./implementation/walkthrough.md)، [code-review-report.md](./implementation/code-review-report.md) |
| **پرامپت‌های طراحی (Stitch Prompts)** | [`stitch-prompts/`](./stitch-prompts/) | [stitch_mobile_app_master_prompt.md](./stitch-prompts/stitch_mobile_app_master_prompt.md)، [stitch_light_theme_master_prompt.md](./stitch-prompts/stitch_light_theme_master_prompt.md)، [stitch_light_theme_audit_and_prompts.md](./stitch-prompts/stitch_light_theme_audit_and_prompts.md) |
| **مشخصات مرجع (Reference Specs)** | [`reference-specs/`](./reference-specs/) | [rizkharj_parity_ledger.md](./reference-specs/rizkharj_parity_ledger.md)، [rizkharj_api_contracts.json](./reference-specs/rizkharj_api_contracts.json)، [rizkharj_assets_catalog.json](./reference-specs/rizkharj_assets_catalog.json) |
| **اسکرین‌ها و طرح‌های Stitch** | [`stitch_assets/`](./stitch_assets/) | ۱۳ اسکرین اصلی (`HTML`/`JSON`/`PNG`) + پوشه `light_mode/` (۹ اسکرین) + پوشه `new_screens/` (۶ اسکرین جدید) |

---

## ۳. پشته فنی و وابستگی‌های پین‌شده (`pubspec.yaml`)

- **Dart SDK:** `^3.13.5`
- **مدیریت وضعیت (State Management):** `provider: ^6.1.5+1` (`AppProvider` و `AuthProvider`)
- **ذخیره‌سازی محلی:** `shared_preferences: ^2.5.6`
- **بومی‌سازی و تقویم:** `flutter_localizations` + `intl: ^0.20.3` (`generate: true` از `lib/l10n/app_fa.arb` و `app_en.arb`)
- **امنیت و رمزنگاری:** `local_auth: ^2.3.0` (اثر انگشت / تشخیص چهره) + `crypto: ^3.0.8` (هش PIN و Checksum `SHA-256` بکاپ)
- **شبکه، فایل و اشتراک‌گذاری (بکاپ و Google Drive):** `http: ^1.6.0`، `file_picker: ^13.3.3`، `share_plus: ^13.3.1`، `path_provider: ^2.1.6`
- **گرافیک و آیکون:** `flutter_svg: ^2.3.2`، `cupertino_icons: ^1.0.8`
- **تایپوگرافی و فونت:** فونت محلی `Vazirmatn` (`assets/fonts/Vazirmatn-UI-{Regular,Medium,SemiBold,Bold,ExtraBold}.ttf`) ثبت‌شده در `pubspec.yaml` با `letterSpacing: 0` در `AppTheme`

---

## ۴. معماری لایه‌ای و ساختار کد (`lib/`)

اپلیکیشن از معماری ۳ لایه با جریان داده یک‌طرفه پیروی می‌کند:

```text
Presentation Layer (lib/presentation/)
  ├── screens/ (11 صفحه تمام‌صفحه)
  └── widgets/ (ویجت‌های مشترک + 7 BottomSheet)
          ▲  listen / dispatch
State & Domain Layer (lib/providers/ & lib/core/)
  ├── AppProvider (مدیریت تراکنش، حساب، وام، بدهی، دارایی، هدف، دفتر، بکاپ)
  ├── AuthProvider (قفل PIN، بیومتریک، هش امنیتی)
  └── Core Engines (FinancialMath, JalaliEngine, CurrencyFormatter, CryptoUtils, ExportUtils)
          ▲  read / persist
Data Layer (lib/data/)
  ├── models/ (9 مدل دامنه)
  └── services/ (StorageService, LocalBackupService, GoogleDriveService)
```

### ۴.۱ نقشه دقیق فایل‌های کد منبع

#### لایه هسته (`lib/core/`)
- **تم و رنگ‌ها:** `theme/app_colors.dart` (تم تاریک `#0F1720` / روشن هم‌تراز با مرجع `#F8FAFC` و `#F1F5F9`، آکسنت زمردی `#3FBC99`، مرجانی `#FF7B51`، بنفش `#7C69EF`، طلایی `#E0B94A`، `skyBlue` `#0284C7`، ۹ رنگ موجودیت)، `theme/app_theme.dart` (فونت `Vazirmatn` و `letterSpacing: 0`)
- **موتورهای دامنه و ریاضی:**
  - `utils/jalali_engine.dart`: الگوریتم نجومی ۳۳ ساله کبیسه‌گیری جلالی و تبدیل دوطرفه دقیق با میلادی/JDN
  - `utils/financial_math.dart`: حلگر عددی Bisection (۸۰ تکرار) برای سود ضمنی وام، تولید جدول کامل اقساط (`generateAmortizationSchedule`)، و شبیه‌ساز Snowball / Avalanche با انتقال اقساط آزادشده
  - `utils/currency_formatter.dart`: تبدیل ارقام فارسی (`۰-۹`)، فرمت سه‌رقمی زنده هنگام تایپ، `formatDigits` برای اعداد غیرمالی (سال تقویم، شمارنده‌ها بدون کاما) و `numberToPersianWords` برای تبدیل حروفی مبالغ
  - `utils/crypto_utils.dart`: تولید Salt/Hash با `SHA-256` و اعتبارسنجی Checksum فایل‌های پشتیبان
  - `utils/export_utils.dart`: تولید خروجی `CSV` (با UTF-8 BOM)، تولید گزارش `PDF 1.4` و رمزنگاری/رمزگشایی فایل‌های `.rkz` با `PBKDF2-HMAC-SHA256` (۱۰۰٬۰۰۰ تکرار) + `AES-256-CTR-HMAC-SHA256`
  - `utils/icon_helper.dart`
- **ثابت‌ها و بومی‌سازی:** `constants/currencies.dart` (۱۵۶ ارز)، `constants/default_categories.dart` (۳۴ دسته سلسله‌مراتبی)، `localization/l10n.dart`، و فایل‌های ARB در `lib/l10n/` (`app_fa.arb`، `app_en.arb`)

#### لایه داده (`lib/data/`)
- **مدل‌ها (`models/`):** `account_model.dart`، `transaction_model.dart`، `category_model.dart`، `loan_model.dart`، `person_model.dart`، `asset_model.dart`، `goal_model.dart`، `book_model.dart`، `recurring_rule_model.dart`
- **سرویس‌ها (`services/`):** `storage_service.dart` (ذخیره‌سازی و خروجی/ورودی بکاپ با اعتبارسنجی Checksum و ساختار JSON)، `local_backup_service.dart` (ذخیره فایل `.json` در حافظه گوشی با SAF، آرشیو محلی `HesabKetab_Backups` و اشتراک‌گذاری)، `google_drive_service.dart` (همگام‌سازی ابری و زمان‌بندی بکاپ خودکار)

#### لایه ارائه (`lib/presentation/`)
- **صفحات (`screens/` — ۱۲ صفحه):**
  1. `splash/pure_splash_screen.dart` — اسپلش اسکرین با منوگرام «ح‌ک» و مسیریابی هوشمند
  2. `onboarding/onboarding_screen.dart` — معرفی ۳ مرحله‌ای، انتخاب زبان/تقویم/ارز پایه (`BR-004`) و شروع تور تعاملی
  3. `lock/pin_lock_screen.dart` — قفل پین ۴ رقمی + کی‌پد لمسی + بیومتریک
  4. `main/main_navigation_screen.dart` — چیدمان واکنش‌گرا (موبایل: ۴ تب + FAB، تبلت: کانتینر وسط‌چین، دسکتاپ: `NavigationRail`) + تور راهنمای تعاملی ۸ مرحله‌ای
  5. `home/home_screen.dart` — داشبورد اصلی، کارت موجودی، کاروسل حساب‌ها، پیش‌بینی پایان ماه
  6. `transactions/transactions_screen.dart` — جستجوی زنده، فیلتر نوع، باکس خلاصه ماه (`month-summary`)، تقویم جلالی تعاملی (همراه با جمع روزانه در تبلت/دسکتاپ) و فهرست روزانه
  7. `reports/reports_screen.dart` — بازه‌های ۵گانه (`این ماه`، `۳ ماه`، `۶ ماه`، `۱۲ ماه`، `بازه دلخواه`)، سوییچ `نمودار / جدول`، سوییچ سهم `هزینه / درآمد`، تغییر ماه‌به‌ماه ($\Delta\%$) و خروجی `PDF`
  8. `loans/loans_screen.dart` — مدیریت وام‌ها، محاسبه APR ضمنی، پرداخت قسط، تیک زدن/برداشتن مستقیم اقساط در جدول استهلاک و هم‌ترازی دقیق `dueDay` در تاریخ شروع/اتمام
  9. `debt_planner/debt_planner_screen.dart` — شبیه‌ساز Snowball در برابر Avalanche با اسلایدر بودجه مازاد
  10. `books/books_screen.dart` — ایجاد، ویرایش و جابه‌جایی بین دفاتر مالی
  11. `recurring/recurring_rules_screen.dart` — مدیریت قبوض و تراکنش‌های تکرارشونده (افزودن، ویرایش، توقف/فعال‌سازی، اجرای آنی و حذف)
  12. `settings/settings_screen.dart` — تم، زبان، تقویم، نرخ تسعیر ارزهای هم‌زمان، یادآور سررسید اقساط، امنیت، بکاپ محلی (`.json`)، بکاپ رمزدار (`.rkz`)، خروجی `CSV` و `Google Drive`
- **ویجت‌ها و کشوهای پایین (`widgets/`):**
  - ویجت‌های کلیدی: `balance_card.dart`، `chart_widgets.dart`، `custom_keypad.dart`، `jalali_calendar_widget.dart`، `app_date_picker_dialog.dart`
  - کشوهای `bottom_sheets/`: `new_transaction_sheet.dart`، `new_account_sheet.dart`، `add_asset_sheet.dart`، `add_contact_debt_sheet.dart`، `new_savings_goal_sheet.dart`، `manage_categories_sheet.dart`، `set_monthly_budget_sheet.dart`

---

## ۵. موتورهای محاسباتی و قواعد تجاری کلیدی

1. **نرخ سود ضمنی وام (Implied APR Solver):**  
   با داشتن اصل وام ($P$)، قسط ماهانه ($A$) و تعداد ماه ($n$)، معادله $f(r) = P \cdot r - A(1 - (1+r)^{-n}) = 0$ با **۸۰ تکرار روش تنصیف (Bisection)** در بازه $r \in [10^{-7}, 5.0]$ حل می‌شود ($\text{APR} = r \times 12 \times 100\%$).
2. **شبیه‌ساز تسویه بدهی (Snowball vs Avalanche):**  
   - **Snowball:** اولویت‌بندی صعودی بر اساس کمترین مانده بدهی برای ایجاد انگیزه سریع.
   - **Avalanche:** اولویت‌بندی نزولی بر اساس بیشترین نرخ سود برای بیشترین صرفه‌جویی مالی.
   - در هر دو حالت، پس از تسویه هر بدهی، مبلغ قسط آزادشده به‌صورت خودکار به استخر پرداخت مازاد ماه بعد اضافه می‌شود.
3. **تقویم نجومی جلالی و پشتیبانی دوگانه:**  
   چرخه کبیسه ۳۳ ساله (`[1, 5, 9, 13, 17, 22, 26, 30]`) همراه با سوییچ پویای `RTL`/`LTR` و تقویم جلالی/میلادی در انتخابگر تاریخ و جدول اقساط.
4. **جداسازی کامل دفاتر مالی:**  
   تمام مدل‌ها (از جمله `RecurringRuleModel`) دارای `bookId` هستند و `AppProvider` در سطح متدها و کوئری‌ها دسترسی داده‌ها را به دفتر فعال محدود می‌کند.
5. **موتور تراکنش‌های تکرارشونده و قبوض:**  
   در شروع نشست و با فراخوانی `processDueRecurringRules()`، قوانین فعال سررسیدشده به‌صورت خودکار به تراکنش تبدیل و در موجودی حساب اعمال می‌شوند.
6. **نرخ تسعیر ارزهای هم‌زمان:**  
   `AppProvider` نرخ‌های تبدیل هر ارز نسبت به ارز پایه (`rates`) را ذخیره کرده و موجودی حساب‌های ارزی را در `totalLiquidBalance` تجمیع می‌کند.
7. **تیک مستقیم اقساط و تراز تاریخ سررسید وام:**  
   تغییر مستقیم `paidInstallments` از جدول استهلاک (`setLoanPaidInstallments`) و انتقال خودکار قسط اول به ماه بعد در صورت کوچک‌تر بودن `dueDay` از روز شروع (`LoanModel.computeJalaliInstallmentDate` / `computeGregorianInstallmentDate`).

---

## ۶. نگاشت اسکرین‌های طراحی Stitch (`stitch_assets/`)

| دسته | فایل‌های مرجع در `docs/stitch_assets/` | پوشش در Flutter |
| :--- | :--- | :--- |
| **۱۳ اسکرین اصلی** | `01_home_dashboard` تا `13_snowball_avalanche` (`png`/`html`/`json`) | هر ۱۳ اسکرین در صفحات و BottomSheetهای متناظر پیاده‌سازی شده‌اند |
| **۹ اسکرین تم روشن (`light_mode/`)** | `01_books_management_light` تا `09_debt_planner_light` | تم روشن پویا در کل صفحات (`AppTheme.lightTheme` و `AppColors`) |
| **۶ اسکرین جدید (`new_screens/`)** | `01_amortization_schedule`، `02_new_account_sheet`، `03_tactile_pin_keypad`، `04_settings_gdrive_light`، `05_splash_screen_dark`، `06_splash_screen_light` | جدول اقساط وام، شیت حساب جدید، کی‌پد پین، تنظیمات Google Drive و اسپلش دوحالته |

---

## ۷. پیکربندی پلتفرم، تحلیل ایستا و جزئیات سرویس‌ها

### ۷.۱ پیکربندی اندروید (`android/`)
- **شناسه برنامه (`namespace` و `applicationId`):** `com.hesabketab.app.hesab_ketab` در [`android/app/build.gradle.kts`](../android/app/build.gradle.kts)
- **نسخه جاوا / کاتلین:** `JavaVersion.VERSION_17` و `JvmTarget.JVM_17`
- **اکتیویتی اصلی (`MainActivity.kt`):** ارث‌بری از `FlutterFragmentActivity` (الزامی برای نمایش دیالوگ بیومتریک `local_auth`)
- **دسترسی‌های `AndroidManifest.xml`:** `INTERNET`، `USE_BIOMETRIC`، `USE_FINGERPRINT` و نام نمایشی `حساب کتاب`
- **امضای انتشار (`release`):** در حال حاضر `signingConfig = signingConfigs.getByName("debug")` تنظیم شده و برای انتشار استور نیازمند تنظیم Keystore اختصاصی است.

### ۷.۲ پیکربندی بومی‌سازی و تحلیل ایستا
- **[`l10n.yaml`](../l10n.yaml):** مسیر `lib/l10n`، فایل الگو `app_en.arb`، کلاس خروجی `AppLocalizations` (`app_localizations.dart`) با `nullable-getter: false`.
- **[`analysis_options.yaml`](../analysis_options.yaml):** مبتنی بر `package:flutter_lints/flutter.yaml` با مستثنی‌کردن `build/**`, `android/**`, `ios/**`, `web/**`, `macos/**`.

### ۷.۳ جزئیات سرویس‌های ذخیره‌سازی، امنیت و بکاپ
- **`StorageService` & `LocalBackupService`:** ذخیره‌سازی در `SharedPreferences` با دو کلید `hesabketab.v1` و `hesabketab.settings.v1`، اعتبارسنجی JSON داخلی و Checksum `SHA-256`، ذخیره فایل در حافظه گوشی (`FilePicker.saveFile`) و آرشیو محلی `HesabKetab_Backups`.
- **`ExportUtils`:** خروجی `CSV` (UTF-8 BOM)، گزارش `PDF 1.4` و رمزنگاری/رمزگشایی فایل‌های `.rkz` (`PBKDF2-HMAC-SHA256` + `AES-256-CTR-HMAC-SHA256`).
- **`GoogleDriveService`:** پشتیبانی از خروجی بکاپ و اشتراک‌گذاری (`uploadBackupAndShare`)، ارتباط مستقیم با Drive API (`uploadDirectToDriveApi`، `listDriveApiBackups`، `downloadDriveApiFile`)، انتخاب فایل بازیابی با `file_picker` (`pickAndLoadBackupFile`) و زمان‌بندی خودکار (`GoogleDriveBackupFrequency`).
- **`AuthProvider`:** مدیریت پین (`setPin`، `removePin`، `lockApp`، `reloadSettings` پس از بازیابی بکاپ) و بیومتریک سخت‌افزاری (`checkBiometricAvailability`، `authenticateWithBiometrics`، `toggleBiometrics`).

---

## ۸. وضعیت اپیک‌ها، تست‌ها و راستی‌آزمایی

طبق [sprint-status.yaml](./implementation/sprint-status.yaml)، هر **۱۳ اپیک** (`epic-1` تا `epic-13`) در وضعیت `done` قرار دارند.

- **تست‌های موجود (`test/`):**
  - `test/widget_test.dart`
  - `test/google_drive_and_separator_test.dart`
- **نتیجه آخرین اجرای مستقیم در محیط:**
  - `flutter analyze`: **`No issues found!`**
  - `flutter test`: **`41/41` تست پاس شد (`All tests passed!`)**

---

## ۹. راهنمای سریع توسعه و دستورات اجرا

```bash
cd hesab_ketab

# دریافت وابستگی‌ها
flutter pub get

# بازتولید فایل‌های بومی‌سازی در صورت تغییر ARBها
flutter gen-l10n

# بررسی تحلیل ایستا و تست‌ها
flutter analyze
flutter test

# ساخت خروجی انتشار اندروید (APK)
flutter build apk --release
```
