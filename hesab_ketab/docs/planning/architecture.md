# System Architecture Document: «حساب کتاب» (HesabKetab)

**Project:** HesabKetab Mobile Fintech App  
**Status:** Approved / Implemented  
**Date:** 2026-11-01  
**Author:** Winston (BMad System Architect)  
**Methodology:** BMad Method v6.12.4  

---

## 1. Architectural Philosophy & Layered Structure
HesabKetab follows a strict 3-tier Flutter architecture with unidirectional data flow and reactive state synchronization:

```
┌────────────────────────────────────────────────────────┐
│            Presentation Layer (UI / Widgets)           │
│  - 4-Tab Navigation Shell + Central Notched FAB       │
│  - 13 Screens & Swipeable Bottom Sheets               │
│  - Custom Chart Painters & Tactile Keypad              │
└───────────────────────────▲────────────────────────────┘
                            │ listens / triggers actions
┌───────────────────────────┴────────────────────────────┐
│          State & Domain Layer (Providers & Logic)       │
│  - AppProvider (Financial orchestration & computed)    │
│  - AuthProvider (PIN lock, biometrics, crypto hash)    │
│  - FinancialMath (Implied APR Bisection, Snowball)     │
│  - JalaliEngine (Astronomical Solar Hijri conversions) │
└───────────────────────────▲────────────────────────────┘
                            │ loads / persists
┌───────────────────────────┴────────────────────────────┐
│         Data Layer (Models & Local Persistence)        │
│  - Entities: Account, Transaction, Category, Loan...  │
│  - StorageService (SharedPreferences key: hesabketab)  │
│  - CryptoUtils (PBKDF2/SHA-256 Checksums for Backup)   │
└────────────────────────────────────────────────────────┘
```

---

## 2. Mathematical Engines Specification

### 2.1 Loan Implied APR Solver (Bisection Numerical Method)
Given Principal $P$, monthly installment $A$, and number of months $n$, the monthly interest rate $r$ satisfies:
$$f(r) = P \cdot r - A \left(1 - (1 + r)^{-n}\right) = 0$$
Because this equation has no closed-form algebraic solution, HesabKetab implements an 80-iteration Bisection Numerical Search across the search interval $r \in [10^{-7}, 5.0]$:
- At 80 iterations, numerical error is bounded by $(5.0 - 10^{-7}) \times 2^{-80} < 10^{-24}$.
- Annual Percentage Rate is derived as $\text{APR} = r \times 12 \times 100\%$.

### 2.2 Debt Payoff Simulator (Snowball vs Avalanche)
- **Snowball:** Sorts active debts ascending by outstanding balance ($\min(\text{balance})$). Maximizes psychological momentum.
- **Avalanche:** Sorts active debts descending by interest rate ($\max(\text{APR})$). Maximizes mathematical interest savings.
- **Cashflow Rollover Engine:** When debt $i$ reaches zero balance, its minimum installment $M_i$ is immediately rolled over into the extra payment pool:
  $$\text{Pool}_{t+1} = \text{Budget}_{\text{extra}} + \sum_{j \in \text{Settled}} M_j$$

### 2.3 Astronomical Jalali Calendar Engine
Based on the Roozbeh Pournader / Mohammad Toosi astronomical algorithm:
- 33-year leap cycle remainders: $[1, 5, 9, 13, 17, 22, 26, 30]$ for $(\text{year} \pmod{33})$.
- Bijective mapping between Julian Day Number (JDN), Gregorian dates, and Jalali Solar Hijri dates.
- Persian weekday mapping: Saturday (شنبه = 0) through Friday (جمعه = 6).

---

## 3. Security & Storage Architecture
- **Local-First Database:** Encapsulated in `hesabketab.v1` with JSON serialization.
- **PIN Authentication:** 4-digit numeric code hashed via SHA-256 with project salt `HesabKetabSecureSalt_2026`. Plaintext PINs are never persisted.
- **Backup Verification:** Exported JSON backups carry a SHA-256 cryptographic checksum. Upon restoration, the payload checksum is validated prior to writing to storage to protect against corruption or tampering.

---

## 4. UI / UX Design Tokens & Theming
- **Canvas / Background (Dark):** Dark Canvas `#0F1720`, Dark Surface `#182330`, Dark Elevated `#223042`, Dark Border `#2A3B4F`.
- **Canvas / Background (Light):** Light Canvas `#F8FAFC`, Light Surface `#FFFFFF`, Light Elevated `#F1F5F9`, Light Border `#E2E8F0`.
- **Fintech Accents:** Emerald `#3FBC99` (Brand & Income), Coral `#FF7B51` (Expense & Warning), Gold `#E0B94A` (Assets & Goals), Violet `#7C69EF` (Debts & Loans), Cyan `#00CEC9` (Transfers).
- **Typography & Direction:** Dynamic Directionality (RTL for Persian, LTR for English), Persian Digits formatting (`۰-۹`) when Persian locale active.

---

## 5. Multi-Book (Multi-Ledger) Isolation Architecture
HesabKetab supports multiple isolated financial books/ledgers within a single user workspace:
- **Active Book Context:** Managed by `AppProvider._activeBookId`. Defaults to `book_default`.
- **Scoping Rule:** All entities (`TransactionModel`, `AccountModel`, `PersonModel`, `LoanModel`, `GoalModel`, `AssetModel`) carry an immutable or copyable `bookId: String`.
- **Injection Boundary:** All entry-point bottom sheets (`NewAccountSheet`, `AddAssetSheet`, `AddContactDebtSheet`, `NewSavingsGoalSheet`, `AddTransactionScreen`) bind new entities to `provider.activeBookId`.
- **Defensive Guard:** In `AppProvider.add*` handlers, entities with empty `bookId` or default fallback are guaranteed to be rebound to `_activeBookId`:
  `item.copyWith(bookId: _activeBookId)`.
- **Selector Isolation:** All presentation getters (`accounts`, `transactions`, `persons`, `loans`, `goals`, `assets`) query:
  `list.where((e) => e.bookId == _activeBookId).toList()`.

---

## 6. Google Drive Cloud Sync & Verification Architecture
- **Auth Boundary:** Configurable Google OAuth2 / App Data Scope (`drive.file` / `drive.appdata`).
- **Target Folder Specification:** `Google Drive > HesabKetab_Backups` (Folder Name: `HesabKetab_Backups`).
- **Payload Schema:** 
  ```json
  {
    "version": "1.0",
    "exportedAt": "2026-11-05T14:30:00Z",
    "checksum": "<SHA-256>",
    "activeBookId": "book_default",
    "books": [...],
    "accounts": [...],
    "transactions": [...],
    "loans": [...],
    "goals": [...]
  }
  ```
- **Integrity Verification:** On restore, payload integrity is cryptographically validated via `CryptoUtils.generateChecksum(jsonString) == payload['checksum']` before persisting to `SharedPreferences` to prevent corrupted state restoration.
- **Cache & Fallback:** Latest backup timestamp and payload are cached in secure local preferences (`storage.googleDriveBackupPayload`) allowing offline verification and download simulation.

---

## 7. Amortization Schedule Calculation & Due Date Model
- **Amortization Breakdown:** Each loan contains $N$ installments where monthly payment $A$ is split into interest $I_k$ and principal $P_k$:
  $$I_k = B_{k-1} \times r, \quad P_k = A - I_k, \quad B_k = B_{k-1} - P_k$$
- **Calendar-Aware Due Date Generation:** 
  - Installment $k$ (for $k = 1 \dots n$) computes target calendar month offset:
    $M_k = (M_0 + k - 1) \pmod{12} + 1$, $Y_k = Y_0 + \lfloor (M_0 + k - 1) / 12 \rfloor$.
  - Both Jalali Solar Hijri (`YYYY/MM/DD`) and Gregorian formatting are supported based on active `CalendarType`.
- **Status Classification:**
  - `PAID`: $k \le \text{installmentsPaid}$
  - `DUE_NOW`: $k == \text{installmentsPaid} + 1$
  - `UPCOMING`: $k > \text{installmentsPaid} + 1$

---

## 8. Localization & Dual Calendar Engine
- **Official Localization Subsystem:** Flutter official `flutter_localizations` + `gen_l10n` + ARB (`lib/l10n/app_fa.arb`, `lib/l10n/app_en.arb`) producing type-safe `AppLocalizations`.
- **Clean Accessor:** `context.l10n` extension via `lib/core/localization/l10n.dart` with support for ICU placeholders and compile-time check.
- **Backward Compatibility:** `AppStrings.tr(...)` preserved as a bridge adapter to ensure zero regressions during staged component refactoring.
- **Native Directionality Engine:** `MaterialApp` configured with `supportedLocales` and `localizationsDelegates`, deriving bidirectional layout (RTL for Persian, LTR for English) natively without root hacks.
- **Calendar Types:**
  - `CalendarType.jalali`: Iranian Solar Hijri format with Jalali astronomical calculations.
  - `CalendarType.gregorian`: International standard Gregorian calendar.
- **Auto-Sync & Manual Override:** Switching language automatically synchronizes calendar (`fa` $\rightarrow$ Jalali, `en` $\rightarrow$ Gregorian) while persisting individual manual overrides via `StorageService.calendarType`.
- **Form Date Picker Engine:** `showAppDatePicker` / `AppJalaliDatePickerDialog` (`lib/presentation/widgets/app_date_picker_dialog.dart`) dynamically resolves to an interactive Solar Hijri date picker with year/month selection and 7-column Jalali grid when Jalali calendar is chosen, and falls back to native Gregorian picker when Gregorian is selected.

---

## 9. Installment Due Notification Subsystem
- **Configuration Keys:** `isLoanNotificationEnabled` (boolean) and `loanNotificationLeadDays` (integer: 0, 1, 2, 3, 5, 7 days prior).
- **Notification Scheduling:** Analyzes upcoming due dates from `AppProvider.activeLoans` and calculates scheduled dispatch timestamps:
  $$T_{\text{dispatch}} = T_{\text{due}} - (\text{leadDays} \times 86400 \text{s})$$
- **State Persistence:** Stored in `StorageService` and observed reactively across application lifecycle.

---

## 10. Real-Time Comma Formatter Engine (ThousandsSeparatorInputFormatter)
- **Input Filtering & Sanitation:** Strips non-digit characters while normalizing Persian/Arabic digits (`۰-۹` $\rightarrow$ `0-9`) before grouping.
- **Dynamic Grouping:** Applies 3-digit comma delimiters in real-time as the user types or deletes characters.
- **Selection/Cursor Preservation:** Calculates pre-formatting offset to maintain exact cursor placement, preventing cursor jump to the end of the input field during backspace or mid-text insertion.
- **Universal Sheet Attachment:** Bound via `inputFormatters` on `new_transaction_sheet`, `new_account_sheet`, `add_asset_sheet`, `new_savings_goal_sheet`, `set_monthly_budget_sheet`, `add_contact_debt_sheet`, and `loans_screen`.

---

## 11. Reverse-Engineered Hierarchy & Complete Data Parity Model
- **34 Categorical Hierarchy:** Directly mirrors `rizkharj.com`'s `DEFAULT_CATS`:
  - 14 Primary Expense Categories + 13 Sub-Categories (`parentId` relational mapping).
  - 7 Income Categories.
- **Initial Account Seeding:** Automatically provisions Cash (`acc_cash` - پول نقد) and Bank Account (`acc_bank` - حساب بانکی) with initial 0.0 balances on clean initialization.
- **Asset Units Standard:** Full unit support for precious metals, real estate, and physical items (`گرم`, `مثقال`, `سکه`, `اونس`, `متر مربع`, `عدد`, `سایر…`).
- **Icon Registry:** `IconHelper` maintains constant IconData mappings for zero-error font tree-shaking and zero dynamic runtime font instantiation.

---

## 12. Production Build & Toolchain Architecture
- **Build Engine:** Flutter 3.38+ with Dart 3, Gradle Wrapper 8.14, Android Gradle Plugin 8.11.1, and Kotlin 2.2.20.
- **Asset Optimization:** Font asset `MaterialIcons-Regular.otf` tree-shaken with a 98.5% binary size reduction (from 1,645 KB down to 25 KB).
- **Network Resilience:** AliCloud Maven repository mirror configured to eliminate 403 Google Maven distribution blocks in restricted regions.
- **Release Artifact:** Standalone release APK at `build/app/outputs/flutter-apk/app-release.apk` (57.7 MB) with 100% offline self-containment.

