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

## 4. UI / UX Design Tokens
- **Canvas / Background:** Dark Canvas `#0F1720`, Dark Surface `#182330`, Dark Elevated `#223042`, Dark Border `#2A3B4F`.
- **Fintech Accents:** Emerald `#3FBC99` (Brand & Income), Coral `#FF7B51` (Expense & Warning), Gold `#E0B94A` (Assets & Goals), Violet `#7C69EF` (Debts & Loans), Cyan `#00CEC9` (Transfers).
- **Typography:** RTL Directionality, Persian Digits formatting (`۰-۹`) with standard Persian comma separators.
