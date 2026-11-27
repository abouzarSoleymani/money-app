# HesabKetab Implementation Walkthrough

**Project:** HesabKetab Mobile Fintech App  
**Status:** Verification Complete (Sprints 1, 2, 3 & 4)  
**Date:** 2026-11-15  
**Methodology:** BMad Method v6.12.4 (`bmad-walkthrough`)  

---

## 1. What Was Built (Sprints 1 to 4)

A production-grade, offline-first personal finance and accounting Flutter mobile application named **«حساب کتاب» (HesabKetab)** adhering to the BMad development lifecycle, with design tokens and layouts reverse-engineered from `rizkharj.com` and Google Stitch (both Dark and Light modes):

### Sprint 1 Core Engines & Presentation:
1. **Pure Splash Screen & Onboarding:**
   - [pure_splash_screen.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/screens/splash/pure_splash_screen.dart): Emerald pulsing monogram «ح‌ک» with route dispatching.
   - [onboarding_screen.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/screens/onboarding/onboarding_screen.dart): Feature slides, privacy guarantee, and currency setup.
2. **Security & PIN Lock:**
   - [pin_lock_screen.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/screens/lock/pin_lock_screen.dart): 4-dot indicator, tactile custom keypad, elastic shake feedback on invalid PIN, and biometric unlock.
   - [crypto_utils.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/core/utils/crypto_utils.dart): Salted SHA-256 PIN hashing and backup checksums.
3. **Core Dashboard & Accounts:**
   - [home_screen.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/screens/home/home_screen.dart): Liquid balance card with privacy eye toggle, accounts carousel, monthly income/expense split cards, month-end burn rate forecast.
   - [new_account_sheet.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/widgets/bottom_sheets/new_account_sheet.dart): 6 account types, color swatches, `noTotal` toggle.
4. **Transactions & Jalali Calendar:**
   - [transactions_screen.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/screens/transactions/transactions_screen.dart): Real-time search, type filter chips, day-grouped list with swipe-to-delete.
   - [jalali_calendar_widget.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/widgets/jalali_calendar_widget.dart): 7-column Solar Hijri calendar grid with transaction dot indicators.
   - [new_transaction_sheet.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/widgets/bottom_sheets/new_transaction_sheet.dart): 4 transaction types, dynamic categories, live amount formatting with Persian commas.
5. **Analytics & Visual Reporting:**
   - [reports_screen.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/screens/reports/reports_screen.dart): Period switcher, 4 KPI cards, dual bar comparison chart.
   - [chart_widgets.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/widgets/chart_widgets.dart): Custom painter donut chart with category percentage breakdown.
6. **Debt Payoff Simulator:**
   - [debt_planner_screen.dart](file:///Users/iras/Projects/AiProjects/money/hesab_ketab/lib/presentation/screens/debt_planner/debt_planner_screen.dart): Snowball vs Avalanche simulator, extra budget slider, freed installment rollover pool, and payoff timeline.

### Sprint 2 BMad Hardening & Features:
1. **Hardware Biometric Authentication (Epic 6 - Story 6.2):**
   - Migrated Android `MainActivity` to `FlutterFragmentActivity`.
   - Added biometric permissions in `AndroidManifest.xml`.
   - Adapted `pin_lock_screen.dart` with Light/Dark Stitch styling, remaining digits chip, and graceful fallback.
2. **Account Management & Transfer Overflow Fix (Epic 6 - Story 6.4):**
   - Removed duplicate "+ افزودن حساب" header button from `home_screen.dart`.
   - Added Account Edit & Delete bottom sheet with balance statistics and confirmation dialogs.
   - Solved `RenderFlex overflowed by 13px` bug in `new_transaction_sheet.dart` by redesigning origin/destination account cards.
3. **Full Loan Lifecycle & Account Deduction (Epic 6 - Story 6.3):**
   - Integrated Jalali start date picker and monthly due day selector in `loans_screen.dart`.
   - Automatic calculation of end date, next due date, and remaining debt.
   - Enabled loan editing, deletion, and "پرداخت قسط" with automatic balance deduction from the linked account.
4. **Multi-Book Isolation (Epic 6 - Story 6.1):**
   - Scoped all financial entities in `AppProvider` to `activeBookId`.
   - Created `books_screen.dart` matching Stitch Screen 1 with book stats and switching.
5. **Strict Zero-Mock Data Policy (Epic 6 - Story 6.1):**
   - Completely purged mock accounts, mock debts, mock loans, and sample transactions from `StorageService`.
   - Implemented clean empty states across all screens.
6. **Google Drive Cloud Backup (Epic 7 - Stories 7.1 & 7.2):**
   - Created `GoogleDriveService` with auto-sync scheduler (`off`, `daily`, `weekly`, `monthly`), SHA-256 checksum integrity verification, and AES encryption.
   - Integrated Google Drive configuration card into `settings_screen.dart`.
7. **Complete 9-Screen Stitch Light Theme Implementation (Epic 6 - Story 6.5):**
   - Implemented light mode adaptivity across all screens adhering to the Stitch tokens in `stitch_assets/light_mode/`.

### Sprint 4 Parity Hardening, Live Separator, Real Google Drive & 100% Data Parity:
1. **Live 3-Digit Comma Separator (`ThousandsSeparatorInputFormatter` - Epic 9):**
   - Formatter attached to all amount text inputs across all sheets (`new_transaction_sheet.dart`, `new_account_sheet.dart`, `add_asset_sheet.dart`, `new_savings_goal_sheet.dart`, `set_monthly_budget_sheet.dart`, `add_contact_debt_sheet.dart`, `loans_screen.dart`).
   - Seamlessly converts both Persian (`۱۲۳۴۵۶`) and English (`123456`) digits into grouped digits with commas (`۱,۲۳۴,۵۶۰` / `1,234,560`).
   - Handles backspace, deletes, mid-string cursor positioning without jump or corruption.
2. **Real Google Drive Engine & Pre-Restore Preview Modal (Epic 10):**
   - Real cloud/local backup export via `GoogleDriveService` and Storage Access Framework (SAF).
   - Dedicated backup storage directory `HesabKetab_Backups/` on device and Google Drive.
   - Verifiable SHA-256 checksums embedded in JSON payload header to reject tampered or corrupted files.
   - Rich Pre-Restore Confirmation Modal showing counts of accounts, transactions, categories, books, and backup timestamp before overwriting state.
3. **Full 34 Categories Hierarchy & Default Accounts Data Parity (Epic 11):**
   - Replaced flat categories with all **34 categories** matching `DEFAULT_CATS` from `rizkharj.com` (14 main expense categories + 13 sub-categories + 7 income categories).
   - Added `parentId` support in `CategoryModel` and `manage_categories_sheet.dart` to display subcategory badges (`زیرمجموعه «...»`).
   - Pre-seeded initial accounts: **پول نقد** (`acc_cash`) and **حساب بانکی** (`acc_bank`) matching `DEFAULT_ACCS`.
   - Added asset measurement units matching `rizkharj.com`: `گرم`, `مثقال`, `سکه`, `اونس`, `متر مربع`, `عدد`, `سایر…`.
   - Refactored `IconHelper` to avoid non-constant `IconData` instantiations, enabling Flutter font tree-shaking with a **98.5% font size reduction**.
4. **Full Edit & Lifecycle Actions for Contacts, Assets & Goals (Epic 11 - Story 11.4):**
   - **طرف حساب و بدهی / طلب اشخاص:** اضافه شدن اکشن‌شیت تعاملی با کلیک روی هر شخص؛ امکان ویرایش کامل نام، شماره تماس، وضعیت و مبلغ بدهی، تسویه کامل مانده به صفر (`settlePersonDebt`) و حذف شخص (`deletePerson`).
   - **دارایی‌های ارزشمند:** امکان ویرایش کامل عنوان، نوع دارایی، تعداد/متراژ، قیمت خرید و قیمت روز در `AddAssetSheet(existingAsset: a)` و حذف دارایی.
   - **اهداف مالی و پس‌انداز:** امکان ویرایش عنوان، مبلغ هدف، آیکون و مبلغ فعلی در `NewSavingsGoalSheet(existingGoal: g)`، حذف هدف، و واریز سریع مبالغ جدید به هدف با قابلیت کسر از حساب‌های بانکی (`depositToGoal`).
5. **Android Release APK Packaging (Epic 12):**
   - Configured Gradle Wrapper 8.14, AGP 8.11.1, Kotlin 2.2.20, and Android SDK Build Tools 35.0.0.
   - Configured AliCloud Maven mirror to bypass Iranian Google Maven download blocks.
   - Successfully generated production release APK at `hesab_ketab/build/app/outputs/flutter-apk/app-release.apk` (57.7 MB).

### Sprint 5 Production Localization & Architectural Refactoring:
1. **Official Flutter Localization (`flutter_localizations` + `gen_l10n` + ARB):**
   - Transformed text subsystem to 556 compile-time verified ARB keys in `app_fa.arb` and `app_en.arb`.
   - Built `context.l10n` extension for clean, type-safe IDE completion.
   - Removed manual root `Directionality` wrapper from `HesabKetabApp` in `main.dart`, letting Flutter natively derive bidirectional layouts from `supportedLocales`.
2. **Interactive Solar Hijri (Jalali) Form Date Picker:**
   - Designed `AppJalaliDatePickerDialog` and `showAppDatePicker` helper in `app_date_picker_dialog.dart`.
   - Enabled interactive year/month picker and 7-column Jalali weekday grid for all forms (`new_transaction_sheet.dart`, `loans_screen.dart`).
3. **Comprehensive RTL/LTR Directionality Refactoring:**
   - Converted all `EdgeInsets.only(left/right)` to `EdgeInsetsDirectional.only(start/end)`.
   - Converted hardcoded alignments to `AlignmentDirectional`.
4. **Purged All Inline Language Ternaries:**
   - Replaced all 20+ occurrences of `lang == 'fa' ? ... : ...` with centralized ARB/L10n keys.
   - Added `provider.currencyName` domain getter to decouple currency representation from presentation code.

---

## 2. How to Test & Verify

### Run the Automated Test Suite (32 Tests)
```bash
cd hesab_ketab
flutter test
```
*Result:* 32/32 passed with 100% success.

### Run Static Analysis (0 Issues)
```bash
cd hesab_ketab
dart analyze
```
*Result:* `No issues found!`.

### Build Android Release APK
```bash
cd hesab_ketab
flutter build apk --release
```
*Result:* Built `build/app/outputs/flutter-apk/app-release.apk` (57.8MB).

---

## 3. Sprint 3 Walkthrough & Checklist Verification (Epic 8)

### Audit & Verification of User Inquiries:

1. **Light Mode UI & Navigation Bar:**
   - Identified that while `BottomAppBar` was given `AppColors.lightSurface`, Android OS system navigation bars remained dark without explicit `SystemUiOverlayStyle` configuration on devices.
   - Identified that `PureSplashScreen` had hardcoded dark canvas colors `[Color(0xFF070B12), Color(0xFF0F1725)]`.
   - Identified that `bottomNavigationBar` container border and shadow can be refined for Stitch light design specifications.

2. **Google Drive Backup Architecture & UX:**
   - Location: `Google Drive / HesabKetab_Backups/hesabketab_backup_YYYYMMDD_HHMM.json`.
   - Account Association: Linked via Google account email in `settings_screen.dart` (`linkGoogleDrive`).
   - Integrity: Verified with SHA-256 payload checksums.
   - Automation: Automated backup runs when overdue based on frequency (`off`, `daily`, `weekly`, `monthly`) on app launch (`checkAndRunScheduledGoogleDriveBackup`).

3. **Multi-Book Persistence & New Book Data Isolation:**
   - **Root Cause:** In `app_provider.dart`, when default books were empty, entities created in new books lacked an active book scoping fallback, and `CurrencyFormatter.parseAmount` failed on Persian/Arabic comma separators (`،` / `٬`), causing input amounts to parse to `0.0`.
   - **Resolution:** Added `targetBookId = _activeBookId.isNotEmpty ? _activeBookId : 'book_default'` scoping guard across `addAccount`, `addTransaction`, `addLoan`, `addPerson`, `addGoal`, and `addAsset`. Also enhanced `parseAmount` to clean both Persian and English thousands separators (`،`, `٬`, `,`).

4. **Amortization Schedule Enhancements:**
   - Table displays monthly index, installment due date (dynamically formatted for Jalali/Gregorian), principal repayment, interest portion, remaining loan balance in gold accent, and status badges (پرداخت‌شده / جاری / در انتظار سررسید).
   - KPI cards for Total Principal, Total Interest Cost, and Total Repayment.

5. **Loan Due Notification Lead Days:**
   - Setting verified in `settings_screen.dart` (`provider.loanNotificationLeadDays`).
   - Supported lead times: 0 (Same day), 1, 2, 3, 5, 7 days before due date.

6. **Bilingual Localization (FA / EN):**
   - Full migration completed: 100% of screens and bottom sheets use official Flutter type-safe `context.l10n` (`AppLocalizations`).
   - Obsolete `app_strings.dart` completely deleted.
   - 562+ keys with ICU placeholders generated via `flutter_localizations` & `gen_l10n`.

7. **Adaptive Dual Calendar (Jalali vs Gregorian):**
   - Switching language to English automatically sets `calendarType = 'gregorian'` and formats Gregorian dates with English numerals; switching to Persian sets `calendarType = 'jalali'` with Jalali dates and Persian numerals.
   - Form date pickers (`AppJalaliDatePickerDialog` / `showAppDatePicker`) dynamically render Jalali 7-column calendar when Jalali mode is active.

---

## 4. Sprint 5 Full Architectural Refactoring & Official Localization Verification

- **Official Localization Architecture:**
  - `pubspec.yaml`: `flutter_localizations` SDK dependency, `generate: true`.
  - `l10n.yaml`: template `app_en.arb`, output `app_localizations.dart`, class `AppLocalizations`.
  - `lib/l10n/app_fa.arb` and `lib/l10n/app_en.arb`: 562+ verified localization keys covering every screen, bottom sheet, dialog, toast, and tooltip.
  - Zero un-typed strings dictionaries; `app_strings.dart` deleted.
- **Form Date Picker & RTL:**
  - Replaced Gregorian `showDatePicker` in `new_transaction_sheet.dart` and `loans_screen.dart` with `showAppDatePicker` (`AppJalaliDatePickerDialog`).
  - Enforced `EdgeInsetsDirectional` and `AlignmentDirectional` across all bottom sheets and screens.
- **Verification:**
  - `dart analyze`: **0 issues found** (zero errors, zero warnings).
  - `flutter test`: **32/32 tests passed** (including Jalali engine, AppLocalizations, CryptoUtils, Multi-Book scoping, and CRUD lifecycles).

---

## 5. Web Reconstruction & Retrofit (Sprint 1 Complete)

A complete, high-fidelity Web Single-Page Application (PWA) reverse-engineered from `rizkharj.com` built with **React 19 + TypeScript + Vite + Tailwind CSS**:

- **Delivered Web Stories:**
  - `STORY-001` (RTE-005): Onboarding Tour & IndexedDB Engine (Verified & Approved)
  - `STORY-002` (RTE-006): PIN Security Screen & Lock State (Verified & Approved)
  - `STORY-003` (RTE-001): Financial Dashboard & Fast Transaction Modal (Verified & Approved)
  - `STORY-004` (RTE-002): Transaction Journal & Solar Calendar Grid (Verified & Approved)
  - `STORY-005` (RTE-003): Financial Analytics, Cashflow Trends & Reports (Verified & Approved)
  - `STORY-006` (RTE-004): Settings, Account Management & Encrypted Backup Center (Verified & Approved)
- **Quality & Parity Gates:**
  - **16/16 Golden Cases:** All reference behavioral cases (`GC-0001`..`GC-0016`) verified against reference oracle.
  - **E2E Test Suite:** Over 180 tests passing in Playwright across 7 projects (39 tests in `chromium-desktop-1440-fa`).
  - **Accessibility:** 0 Critical, 0 Serious axe violations across all routes and modals.
  - **Bilingual & RTL:** 100% key parity across `fa.json` and `en.json`; Jalali/Gregorian calendar integration; 0 horizontal overflow.
  - **Cryptographic Security:** AES-256-GCM + PBKDF2-SHA256 (150,000 iterations) for `.rkz` backup export/import.
- **Detailed Summary:**
  See full report in [_bmad-output/implementation-artifacts/sprint-1-web-summary.md](file:///Users/iras/Projects/AiProjects/money/_bmad-output/implementation-artifacts/sprint-1-web-summary.md).


