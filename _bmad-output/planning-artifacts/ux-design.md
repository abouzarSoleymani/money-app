# UX Design Specification: «حساب کتاب» (HesabKetab)

**Project:** HesabKetab Mobile Fintech App  
**Status:** Approved / Implemented  
**Date:** 2026-11-01  
**Author:** Sally (BMad UX Designer)  
**Methodology:** BMad Method v6.12.4  

---

## 1. UX Design Principles & Form Factor
1. **Strictly Mobile-Only:** Ergonomic bottom-thumb reach zone. Central notched Floating Action Button (`+`) allows single-tap transaction entry.
2. **Native Bottom Sheets:** All data collection sheets (New Transaction, New Account, Add Contact, Add Asset, New Savings Goal) use dismissible, swipeable bottom sheets with native drag handles and keyboard auto-padding.
3. **Persian & RTL Native Ergonomics:** All navigation, carousels, lists, and numbers are rendered in native right-to-left flow (`TextDirection.rtl`). Number inputs feature live thousands comma grouping with Persian numerals (`۱۲,۵۰۰,۰۰۰ تومان`).
4. **Instant Visual Feedback:**
   - Security Keypad: Tactile circular buttons with elastic shake on error and glowing 4-dot progress indicators.
   - Calendar Grid: Colored dots under day numbers (Green = Income, Red = Expense).
   - Balance Privacy: One-tap eye toggle transforms financial balances into masked `••••••` placeholders.

---

## 2. Stitch Screen UI Mapping

### Screen 01: داشبورد خانه (Home Dashboard)
- **Top Header:** Active Book selector popup pill (`حساب شخصی`, `دفتر کاری`, `+ افزودن دفتر جدید`), theme toggle icon, notification bell.
- **Master Balance Card:** Gradient container (`#1E2D3D` to `#131D28`), glowing border, liquid balance, net worth subtitle, quick action chips (واریز، برداشت، انتقال، گزارش).
- **Accounts Carousel:** Horizontal scrollable bank cards displaying card number mask (`۶۲۱۹-****-****-۴۵۸۹`), balance, type indicator, and `+ افزودن حساب` card.
- **Split Monthly Cards:** Dual cards for Income (Emerald) and Expense (Coral).
- **Month-End Burn Rate Card:** Displays projected net savings and warning/safe indicators.
- **Recent Transactions:** Last 5 transactions with category icons, Persian date, amount, and 'مشاهده همه' link.

### Screen 02: تراکنش‌ها و تقویم شمسی (Transactions & Calendar)
- **Search & Filter:** Search bar with live query filtering, filter chips (همه، هزینه‌ها، درآمدها، انتقال‌ها).
- **Interactive Jalali Calendar Grid:** 7 columns (ش، ی، د، س، چ، پ، ج), month navigation chevrons, day indicators for income/expense.
- **List / Calendar Toggle:** Easily toggle between calendar view and full transaction list.
- **Grouped Items:** Day-by-day transaction grouping with daily total expense/income summaries.

### Screen 03: تحلیل و گزارش‌ها (Reports & Analytics)
- **Period Switcher:** Segmented tabs for This Month, 3 Months, and This Year.
- **4 KPI Cards:** Total Income, Total Expense, Net Savings, Savings Rate %.
- **Dual Bar Comparison Chart:** Visual progress bars for income vs expense.
- **Category Donut Breakdown:** Custom animated canvas donut chart with center total and detailed percentage legend.

### Screen 04: اسپلش اسکرین و ورود (Splash & Onboarding)
- **3-Step Carousel:** Feature illustrations for local offline security, Jalali calendar, and debt simulator.
- **Currency Setup:** Base currency selection (تومان، ریال، دلار، یورو).
- **CTA:** Full-width rounded action button ('شروع حساب کتاب').

### Screen 05: کشوی ثبت تراکنش جدید (New Transaction Sheet)
- **4 Type Tabs:** هزینه (Expense), درآمد (Income), انتقال (Transfer), تسویه بدهی (Debt Repayment).
- **Live Amount:** Persian formatted amount input with currency suffix.
- **Category Matrix:** Horizontal scrollable category items with circular icons and active borders.
- **Dynamic Selectors:** Source account, target account (for transfer), contact person (for debt).

### Screen 06: پرده امنیتی و پین‌کد (PIN & Biometric Lock)
- **Visuals:** Security shield icon, 4-dot glowing indicator.
- **Tactile Keypad:** 1-9, biometric fingerprint button, 0, and backspace.
- **Error Feedback:** Elastic horizontal shake animation and snackbar notice on mismatch.

### Screen 07: وام‌ها و برنامه‌ریزی بدهی (Loans & APR Planner)
- **Implied APR Calculator:** Real-time numerical solver calculating true APR % from Principal, Installment, and Months.
- **Active Loans List:** Installment progress bars, paid vs total count, remaining balance.
- **Actions:** 'پرداخت قسط' with automatic account balance deduction; 'جدول استهلاک' modal.

### Screen 08: تنظیمات و مدیریت دفاتر (Settings & Modules)
- **Active Book Card:** Profile monogram, active ledger name, offline badge.
- **Grouped Sections:** General (Dark/Light mode, Currency, Jalali), Security (PIN, Biometrics), Modules (Accounts, Contacts, Goals, Assets), Backup (Encrypted Export/Import).

### Screens 09 to 13: Bottom Sheets & Simulator
- **Screen 09:** New Savings Goal Sheet (Target amount, current saved, deadline, icon).
- **Screen 10:** Pure Splash Screen (Emerald pulsing monogram «ح‌ک» and route dispatcher).
- **Screen 11:** New Account Sheet (Account types, balance, color swatches, `noTotal` toggle).
- **Screen 12:** Add Contact & Debt Sheet (Contact name, phone, debt direction, initial balance).
- **Screen 13:** Snowball & Avalanche Simulator (Strategy toggle, extra payment budget slider, payoff date, total interest saved comparison).
