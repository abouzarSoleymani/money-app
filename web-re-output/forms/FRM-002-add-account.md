# Form Specification: FRM-002 — Add/Edit Financial Account Form

> **Form ID:** `FRM-002`  
> **Host Route:** `RTE-004` (Settings, Accounts & Backup Center)  
> **Modal State ID:** `STATE-008`  
> **Linked Business Rule:** `BR-001` (Integer Arithmetic)  
> **Golden Cases:** `GC-0009` (Happy Path Submission), `GC-0010` (Validation Error Path)  
> **Ground Truth Screenshot:** `EV-020` (`web-re-output/evidence/screenshots/reference/RTE-004/modal-add-account.png`)

---

## 1. Field Specification Table

| Field Name | Input Type | Required | Default Value | Validation Rules | Error Code / Key |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `name` | Text (`ae-name`) | Yes | `""` | Non-empty string, trimmed, 1 to 50 characters | `NAME_REQUIRED` |
| `type` | Segmented Chips (`ae-type`) | Yes | `BANK` (`حساب بانکی`) | Must be one of `CASH`, `BANK`, `CREDIT`, `SAVINGS`, `INVESTMENT` | `INVALID_ACCOUNT_TYPE` |
| `currency` | Currency Chip (`ae-currency`) | Yes | Primary App Currency (`TOMAN` / `IRR` / `USD`) | Must exist in supported currencies list | `INVALID_CURRENCY` |
| `initial_balance` | Number / Text (`ae-initial`) | No | `0` | Non-negative integer Toman (`BR-001`) | `INVALID_INITIAL_BALANCE` |
| `is_negative` | Toggle (`ae-neg`) | No | `+` (false) | Boolean toggle indicating negative initial balance | `INVALID_SIGN` |

---

## 2. Conditional Dependency Tree

```mermaid
graph TD
    Trigger["User clicks Add Account CTA (ELM-013)"] --> ModalOpen["Modal Dialog Opens (STATE-008)"]
    ModalOpen --> AccountTypeSelection["Select Account Type (Cash, Bank, Credit, Savings, Investment)"]
    AccountTypeSelection --> AccountNameEntry["Enter Account Name (ae-name)"]
    AccountNameEntry --> CurrencySelection["Select Account Currency (Toman, Dollar, etc.)"]
    CurrencySelection --> BalanceEntry["Enter Initial Balance (ae-initial) with +/- toggle"]
    
    BalanceEntry --> FormValidation["Validate: Name != '' && Balance >= 0"]
    FormValidation -->|Valid| SaveAccount["Persist to IndexedDB 'accounts' store"]
    FormValidation -->|Invalid (Empty Name)| ShowError["Display Inline Error: 'نام حساب الزامی است'"]
    
    SaveAccount --> UpdateUI["Close Modal, Refresh Accounts List & Balance Totals"]
```

---

## 3. Exact Error Messages & ARIA Alerts

| Scenario | Persian Display Text (`fa-IR`) | English Display Text (`en-US`) | ARIA Live / Role |
| :--- | :--- | :--- | :--- |
| Account name is empty | `نام حساب الزامی است` | `Account name is required` | `role="alert"` (inline) |
| Invalid characters in balance | Only digits accepted; non-digits stripped | Only digits accepted | Native input mask |
| Account with duplicate name | `حسابی با این نام قبلاً ثبت شده است` | `An account with this name already exists` | `role="alert"` |

---

## 4. Synthetic Test Matrix & Golden Case Mapping

| Test Case | Account Name | Type | Currency | Initial Balance | Expected Outcome | Mapped Golden Case |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-ACC-01** | `بانک پاسارگاد` | `BANK` | `TOMAN` | `5000000` | Account created in IndexedDB, modal closes, balance appears in accounts list | `GC-0009` (Happy Path) |
| **TC-ACC-02** | `""` (Empty) | `BANK` | `TOMAN` | `0` | Validation fails; field error displayed for name | `GC-0010` (Error Path) |
| **TC-ACC-03** | `کیف پول نقد` | `CASH` | `TOMAN` | `250000` | Account created under Cash category | Synthetic Test |
| **TC-ACC-04** | `کارت بلوبانک` | `CREDIT` | `TOMAN` | `0` | Account created under Credit Card category with 0 balance | Synthetic Test |

---

## 5. Submission & IndexedDB Persistence Contract

- **Target Store:** `accounts`
- **Schema Shape:**
  ```typescript
  interface StoredAccount {
    id: string;               // UUID or timestamp slug (e.g. "acc-1700000000")
    name: string;             // Display name (e.g. "بانک سامان")
    type: "CASH" | "BANK" | "CREDIT" | "SAVINGS" | "INVESTMENT";
    currency: string;         // "TOMAN", "IRR", "USD"
    initialBalance: number;   // Stored strictly as integer Toman (BR-001)
    isArchived: boolean;      // Default false
    createdAt: number;        // Epoch timestamp ms
  }
  ```
- **Post-Submission Reactivity:**
  - Active modal closes (`STATE-008` -> `STATE-007`).
  - Account becomes immediately available in `FRM-001` account selector dropdowns.

