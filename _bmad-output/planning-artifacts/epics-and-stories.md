# Epics and User Stories: «حساب کتاب» (HesabKetab)

**Project:** HesabKetab Mobile Fintech App  
**Status:** Approved / Implemented  
**Date:** 2026-11-01  
**Author:** Mary (BMad Business Analyst) & John (Product Manager)  

---

## Epic 1: Core Financial Engine & Astronomical Jalali Calendar
- **Story 1.1:** Implement pure Dart Jalali engine with 33-year leap cycle astronomical algorithm and bijective Gregorian conversions (`jalali_engine.dart`).
- **Story 1.2:** Implement Persian digits converter (`۰-۹`), comma thousands formatting, and currency symbols (`currency_formatter.dart`).
- **Story 1.3:** Build numerical bisection solver (80 iterations) for loan implied APR and debt snowball/avalanche simulation (`financial_math.dart`).
- **Story 1.4:** Define dark/light fintech theme, custom cards, bottom sheets, and input decorations (`app_theme.dart`, `app_colors.dart`).

## Epic 2: Authentication, Security & Local Persistence
- **Story 2.1:** Implement `StorageService` using SharedPreferences for `hesabketab.v1` local persistence with default financial dataset.
- **Story 2.2:** Build 4-digit PIN lock screen with tactile custom keypad, 4-dot indicator, and shake error animation (`pin_lock_screen.dart`, `custom_keypad.dart`).
- **Story 2.3:** Implement biometric unlock support and security toggle in settings.
- **Story 2.4:** Build backup export and import mechanism with SHA-256 integrity checksum verification.

## Epic 3: Dashboard, Accounts & Transaction Lifecycle
- **Story 3.1:** Implement Pure Splash screen with emerald glow monogram (`pure_splash_screen.dart`).
- **Story 3.2:** Implement interactive Onboarding with currency picker (`onboarding_screen.dart`).
- **Story 3.3:** Build Home Dashboard with liquid balance card, privacy eye toggle, and multi-book switcher (`home_screen.dart`, `balance_card.dart`).
- **Story 3.4:** Build Accounts horizontal carousel and New Account Bottom Sheet with 6 account types (`new_account_sheet.dart`).
- **Story 3.5:** Build New Transaction Bottom Sheet with 4 types (Expense, Income, Transfer, Debt), category grid, and live balance updates (`new_transaction_sheet.dart`).
- **Story 3.6:** Build Transactions & Jalali Calendar screen with real-time text search, type filters, and day selection (`transactions_screen.dart`, `jalali_calendar_widget.dart`).

## Epic 4: Analytics, Visual Reporting & Month-End Forecast
- **Story 4.1:** Implement Month-End Spending Forecast based on daily variable burn rate and fixed obligations.
- **Story 4.2:** Build Reports screen with period switcher (This Month, 3 Months, This Year) and 4 top KPI summary cards (`reports_screen.dart`).
- **Story 4.3:** Build custom Donut Chart painter for category expense breakdown with percentage legend (`chart_widgets.dart`).
- **Story 4.4:** Build Dual Bar Chart comparing monthly income vs expenses.

## Epic 5: Advanced Debt Payoff Simulator & Loan Implied APR Planner
- **Story 5.1:** Build Loans screen with loan progress bars, amortization schedule modal, and installment payment deduction (`loans_screen.dart`).
- **Story 5.2:** Build interactive Implied APR calculator in Loans screen with real-time bisection solver feedback.
- **Story 5.3:** Build Snowball vs Avalanche Debt Payoff Simulator with extra monthly budget slider, rollover cashflow engine, and payoff timeline (`debt_planner_screen.dart`).
- **Story 5.4:** Implement Add Contact & Debt Bottom Sheet and Add Asset (Gold/Crypto/Real Estate) Bottom Sheet.
- **Story 5.5:** Implement Settings & Modules screen with theme/currency switcher and book manager (`settings_screen.dart`).

## Epic 6: Multi-Book Isolation, Real Biometrics, Loan Full Lifecycle & UX Hardening
- **Story 6.1:** Zero-Mock Data Policy & Multi-Book Isolation: Strip all mock data from initial storage. Add `bookId` to all financial models and isolate balances, accounts, and transactions by active ledger.
- **Story 6.2:** Real Hardware Biometric Authentication: Integrate `local_auth`, migrate `MainActivity` to `FlutterFragmentActivity`, add Android permissions, and connect biometric sensor prompt.
- **Story 6.3:** Full Loan Tracking Lifecycle: Add loan start date picker, monthly due day, next due date calculation, end date, edit/delete actions, and payment deduction from account.
- **Story 6.4:** Account Management & Transfer Dropdown UX: Remove duplicate Add Account button, add Account Edit & Delete bottom sheet, and restructure transfer selector to eliminate 13px overflow.
- **Story 6.5:** Full Light Theme Polish (Stitch Specifications): Dynamize all presentation screens using downloaded Stitch Light Mode designs and tokens.
- **Story 6.6:** Transaction Ergonomics: Enable Jalali date selection in new transaction sheet and allow editing/viewing transaction details.
- **Story 6.7:** Multi-Book Persistence Bugfix: Pass active `bookId` across all account, asset, contact, and goal bottom sheets, and apply defensive scoping guards in `AppProvider`.

## Epic 7: Google Drive Backup & Cloud Auto-Sync
- **Story 7.1:** Google Drive Backup Engine: Create Google Drive cloud backup service with encrypted JSON payload, checksum verification, and OAuth/Drive client management.
- **Story 7.2:** Auto-Backup Scheduler & Settings UI: Add Google Drive settings section with frequency options (Daily, Weekly, Monthly, Disabled), last sync status, and manual backup trigger.
- **Story 7.3:** Google Drive UX Transparency & Restore Flow: Account linking dialog with Gmail status badge, storage folder visibility (`Google Drive > HesabKetab_Backups`), and one-tap restore with confirmation guard.

## Epic 8: Enhanced Amortization Schedule & Installment Notifications
- **Story 8.1:** Enhanced Amortization Schedule: Month-by-month exact installment due dates (Jalali & Gregorian), interactive status chips (Paid, Current Due, Upcoming), and summary KPI header (Principal, Interest, Total Repayment).
- **Story 8.2:** Installment Due Reminders: Dedicated settings section to toggle loan notifications and configure lead-time days (same day, 1, 2, 3, 5, 7 days before due date).

## Epic 9: Multi-Language (FA/EN) & Adaptive Dual Calendar (Jalali/Gregorian)
- **Story 9.1:** Multi-Language Support: Comprehensive localization dictionary (`AppStrings`) for Persian and English with dynamic RTL/LTR `Directionality` switching in `main.dart`.
- **Story 9.2:** Adaptive Dual Calendar: Synchronize language to active calendar (Persian $\rightarrow$ Jalali, English $\rightarrow$ Gregorian) with independent preference selector in Settings.

## Epic 10: Live 3-Digit Comma Formatter (ThousandsSeparatorInputFormatter)
- **Story 10.1:** Real-Time Comma Formatter: Implement `ThousandsSeparatorInputFormatter` with support for English digits, Persian/Arabic digits, and cursor preservation.
- **Story 10.2:** Form Integration: Apply real-time 3-digit comma formatting to all amount fields across transaction, account, loan, asset, contact debt, and budget sheets.

## Epic 11: Real Google Drive Cloud Sync & Verification Engine
- **Story 11.1:** Real Cloud Export & SAF Integration: Connect `GoogleDriveService` with Android Storage Access Framework (SAF) to save backups directly to Google Drive or local storage in `HesabKetab_Backups/`.
- **Story 11.2:** Verifiable SHA-256 Checksums: Enforce cryptographic integrity verification on exported and imported JSON payloads to prevent corrupted or tampered data from loading.
- **Story 11.3:** Pre-Restore Statistics Preview Modal: Build a rich confirmation sheet displaying backup timestamp, counts of accounts, transactions, categories, and books before executing state restore.

## Epic 12: Reverse-Engineered Hierarchy & Complete Data Parity
- **Story 12.1:** Full 34 Categories Hierarchy: Extract and map all 34 parent-child categories from `rizkharj.com` (14 main expense categories, 13 sub-categories, 7 income categories).
- **Story 12.2:** Default Accounts & Asset Units Seeding: Pre-seed cash (`acc_cash`) and bank (`acc_bank`) accounts, and support the full asset unit catalog (گرم, مثقال, سکه, اونس, متر مربع, عدد, سایر…).
- **Story 12.3:** Vector Icon Catalog Optimization: Ensure 100% of category and asset icons are mapped in `IconHelper` and optimize font tree-shaking for a 98.5% size reduction.

## Epic 13: Android Production Release APK Packaging
- **Story 13.1:** Build Toolchain Modernization: Configure Gradle 8.14, AGP 8.11.1, Kotlin 2.2.20, and Android SDK Build Tools 35.0.0.
- **Story 13.2:** Dependency Mirroring: Configure AliCloud Maven mirror to resolve 403 network restrictions in Iran.
- **Story 13.3:** Production APK Generation: Build signed release APK (`app-release.apk`) verified with 26/26 automated unit and integration tests passing.

