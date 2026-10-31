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
