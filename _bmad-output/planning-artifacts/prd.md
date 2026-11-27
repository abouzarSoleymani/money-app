# Product Requirements Document (PRD): «حساب کتاب» (HesabKetab)

**Project:** HesabKetab Mobile Fintech App  
**Status:** Approved / Implemented  
**Date:** 2026-11-01  
**Author:** John (BMad Product Manager)  
**Methodology:** BMad Method v6.12.4  

---

## 1. Executive Summary & Vision
**«حساب کتاب» (HesabKetab)** is a mobile-first, 100% local-offline personal finance & accounting application designed for Persian-speaking individuals and small entrepreneurs. It bridges the critical gap left by cloud-dependent budgeting apps by providing bank-grade security, complete offline data autonomy, exact 33-year leap cycle astronomical Jalali calendar calculations, and sophisticated mathematical engines (Loan Implied APR numerical solver & Snowball/Avalanche debt payoff simulator).

---

## 2. Target Personas & Jobs-to-be-Done (JTBD)
- **Primary Persona:** Professional / Salaried Individual seeking to track multi-account expenses, cashflow burn rate, and savings goals without third-party server privacy leakage.
- **Secondary Persona:** Freelancer & Small Business Owner needing separate ledger books (حساب شخصی vs دفتر کاری), debt/credit settlement with contacts, and loan installment amortization tracking.
- **Key JTBD:**
  1. *When* I spend or earn money, *I want to* log it in under 3 seconds with Persian numerals and category icons, *so that* I have complete clarity on my daily burn rate.
  2. *When* I take out a bank loan with nominal fees, *I want to* calculate the real implied APR via numerical search, *so that* I know the true annualized borrowing cost.
  3. *When* I have multiple debts, *I want to* simulate Snowball vs Avalanche payoff with freed cashflow rollovers, *so that* I become debt-free in the shortest time.
  4. *When* I launch the app, *I want* biometric/4-digit PIN protection and 100% offline local storage, *so that* my financial privacy is never compromised.

---

## 3. High-Level Requirements & Screen Matrix (13 Stitch Screens)

| Screen ID | Stitch Screen Name | Core Requirements |
| :--- | :--- | :--- |
| **01** | داشبورد خانه (Home Dashboard) | Master liquid balance card with eye toggle, net worth display, horizontal accounts carousel, monthly income/expense splits, month-end forecast card, recent transactions. |
| **02** | تراکنش‌ها و تقویم شمسی (Transactions & Calendar) | Real-time text search, type filters (Expense, Income, Transfer), interactive 7-column Jalali calendar with transaction dots, day-by-day grouped list, swipe-to-delete. |
| **03** | تحلیل و گزارش‌ها (Reports & Analytics) | Period selector (This Month, 3 Months, This Year), 4 KPI cards (Income, Expense, Net Savings, Savings Rate %), Dual Bar Chart, Category Donut Chart with percentages. |
| **04** | اسپلش اسکرین و ورود (Splash & Onboarding) | 3 feature highlight slides (100% local privacy, Jalali calendar, Debt simulator), base currency selector, 'شروع حساب کتاب' CTA. |
| **05** | کشوی ثبت تراکنش جدید (New Transaction Sheet) | 4-segment tabs (Expense, Income, Transfer, Debt Repayment), live 3-digit comma-separated amount input while typing (supporting Persian & English digits), account/target account selector, category grid with 34 hierarchical categories, Jalali date. |
| **06** | پرده امنیتی و پین‌کد (PIN & Biometric Lock) | 4-dot indicator, tactile custom keypad with Persian digits, shake animation on error, biometric authentication bypass. |
| **07** | وام‌ها و برنامه‌ریزی بدهی (Loans & APR Planner) | Active loans progress bars, Pay Installment action, Implied APR numerical solver (P, A, n), Enhanced Amortization Schedule modal with exact Jalali/Gregorian installment dates, paid/current status chips, and KPI header. |
| **08** | تنظیمات و مدیریت دفاتر (Settings & Modules) | Active book profile card, Dark/Light theme, currency selector, Multi-language (FA/EN) switcher, Dual Calendar (Jalali/Gregorian) selector, Installment Due Notifications with customizable lead-time, PIN/Biometric toggle, Modules launchpad, Google Drive cloud backup with real SAF document export, SHA-256 checksum verification, and rich pre-restore confirmation modal. |
| **09** | کشوی ثبت هدف پس‌انداز (New Savings Goal) | Goal title, target amount with live comma separator, current saved, deadline, icon picker, color swatch. |
| **10** | اسپلش اسکرین اختصاصی (Pure Splash Screen) | Pulsing emerald monogram «ح‌ک», Persian typography, smooth routing dispatch. |
| **11** | کشوی ثبت حساب جدید (New Account Sheet) | Name, 6 account types (Bank card, Cash, Wallet, Gold, Crypto, Savings), initial balance with live comma separator, `noTotal` toggle, color swatch, multi-book isolation, initial seeding of Cash & Bank accounts. |
| **12** | کشوی ثبت شخص و طرف حساب (Add Contact & Debt) | Contact name, phone, debt direction (طلبکارم vs بدهکارم), initial balance with live comma separator, notes, multi-book isolation. |
| **13** | شبیه‌ساز رهایی از بدهی (Snowball & Avalanche) | Unified debt items, Snowball vs Avalanche strategy switcher, extra monthly budget slider, payoff date & interest saved comparison. |
| **14** | مدیریت دسته‌بندی‌ها (Manage Categories Sheet) | 34 hierarchical categories (14 main expense, 13 sub-categories, 7 income) with parent-child badges, budget limits, custom icon/color picker. |
| **15** | کشوی ثبت دارایی‌ها (Add Asset Sheet) | Asset name, category unit (گرم, مثقال, سکه, اونس, متر مربع, عدد, سایر…), amount, purchase value, live comma separator. |

---

## 4. Non-Functional Requirements (NFR)
- **Local-First & Zero Leakage:** Zero external server telemetry. All data persisted in `hesabketab.v1` via local SharedPreferences.
- **Offline Integrity:** Full functionality including APR bisection, debt payoff simulation, and Jalali conversions function offline without network.
- **Dynamic Directionality & Dual Calendars:** Seamless support for Persian (RTL) with Solar Hijri (Jalali) astronomical calculations and English (LTR) with Gregorian calendar.
- **Multi-Book Robust Scoping:** Guaranteed data persistence and isolation across separate ledger books.
- **Zero Mocks Mandate:** Every single formula, calculation, and UI element is functional with real business logic.
- **Live Input Ergonomics:** Universal 3-digit comma formatting on every monetary input field preserving cursor position and handling Persian/Arabic digits.
- **Cryptographic Cloud Sync:** Google Drive backup engine with SHA-256 payload integrity check and transparent preview before restoration.
- **100% Reverse-Engineering Parity:** Complete data structure, icon mapping, and category hierarchy alignment with `rizkharj.com`.
- **Production APK Packaging:** Fully automated release build with icon font tree-shaking (98.5% reduction) producing a standalone offline APK.
