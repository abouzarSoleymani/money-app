# Form Specification: FRM-001 — New Transaction Form

> **Form ID:** `FRM-001`  
> **Host Route:** `RTE-001` (Home / Financial Dashboard View)  
> **Modal State ID:** `STATE-002`  
> **Linked Business Rule:** `BR-001` (Integer Arithmetic)  
> **Golden Cases:** `GC-0003` (Happy Path Submission), `GC-0004` (Validation Error Path)  
> **Ground Truth Screenshot:** `EV-007` (`web-re-output/evidence/screenshots/reference/RTE-001/modal-new-transaction.png`)

---

## 1. Field Specification Table

| Field Name | Input Type | Required | Default Value | Validation Rules | Error Code / Key |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `type` | Segmented Toggle (`EXPENSE` / `INCOME` / `TRANSFER`) | Yes | `EXPENSE` | Must be one of `EXPENSE`, `INCOME`, `TRANSFER` | `INVALID_TYPE` |
| `amount` | Number / Text (Formatted with commas) | Yes | Empty / `0` | Must be an integer `> 0`. No decimals allowed (`BR-001`) | `AMOUNT_REQUIRED_GREATER_THAN_ZERO` |
| `date` | DatePicker (`AppCalendarAdapter`) | Yes | Today (Jalali in `fa-IR`, Gregorian in `en-US`) | Valid ISO-8601 or Jalali date | `INVALID_DATE` |
| `category_id` | Grid Icon Selector | Conditional (Required if `type` != `TRANSFER`) | First Category or null | Must exist in `categories` store | `CATEGORY_REQUIRED` |
| `account_id` | Dropdown / Select | Conditional (Required if `type` != `TRANSFER`) | Primary Account | Must exist in `accounts` store | `ACCOUNT_REQUIRED` |
| `source_account_id` | Dropdown / Select | Conditional (Required if `type` == `TRANSFER`) | Primary Account | Must exist in `accounts` store | `SOURCE_ACCOUNT_REQUIRED` |
| `destination_account_id` | Dropdown / Select | Conditional (Required if `type` == `TRANSFER`) | Secondary Account | Must exist; must not equal `source_account_id` | `DEST_ACCOUNT_DIFFERENT_REQUIRED` |
| `description` | Textarea / Text Input | No | `""` | Max 255 characters | `DESCRIPTION_TOO_LONG` |

---

## 2. Conditional Dependency Tree

```mermaid
graph TD
    TypeSelection["User selects Transaction Type (ELM-002)"]
    TypeSelection -->|EXPENSE (Default)| ExpForm["Show Category Grid + Account Selector + Amount (Red Accent)"]
    TypeSelection -->|INCOME| IncForm["Show Income Categories + Account Selector + Amount (Green Accent)"]
    TypeSelection -->|TRANSFER| TrfForm["Hide Categories; Show Source & Destination Account (Blue Accent)"]
    
    ExpForm --> ValidateExpense["Validate: Amount > 0 && Category selected && Account selected"]
    IncForm --> ValidateIncome["Validate: Amount > 0 && Income Category selected && Account selected"]
    TrfForm --> ValidateTransfer["Validate: Amount > 0 && Source != Destination Account"]
    
    ValidateExpense -->|Valid| SaveExp["Write to IndexedDB 'transactions' store (negative flow)"]
    ValidateIncome -->|Valid| SaveInc["Write to IndexedDB 'transactions' store (positive flow)"]
    ValidateTransfer -->|Valid| SaveTrf["Write to IndexedDB 'transactions' store (paired transfer records)"]
```

---

## 3. Exact Error Messages & ARIA Alerts

| Scenario | Persian Display Text (`fa-IR`) | English Display Text (`en-US`) | ARIA Live / Role |
| :--- | :--- | :--- | :--- |
| Amount is empty or `0` | `لطفاً مبلغ معتبری وارد کنید` | `Please enter a valid amount` | `role="alert"` (inline) |
| Category unselected (Expense/Income) | `انتخاب دسته‌بندی الزامی است` | `Category selection is required` | `role="alert"` (inline) |
| Transfer source equals destination | `حساب مبدأ و مقصد نمی‌توانند یکسان باشند` | `Source and destination accounts must be different` | `role="alert"` (inline) |
| Non-numeric characters in amount | Only numeric digits accepted; non-digits stripped automatically | Only numeric digits accepted | Native input mask |

---

## 4. Synthetic Test Matrix & Golden Case Mapping

| Test Case | Type | Input Amount | Category / Account | Expected Outcome | Mapped Golden Case |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-01** | `EXPENSE` | `250000` | Category: `CAT-001`, Account: `ACC-001` | Record persisted in IndexedDB, modal closes, balance decrements by 250,000 | `GC-0003` (Happy Path) |
| **TC-02** | `EXPENSE` | `0` | Category: null | Validation fails; field errors displayed for amount and category | `GC-0004` (Error Path) |
| **TC-03** | `TRANSFER` | `1000000` | Source: `ACC-001`, Dest: `ACC-001` | Validation fails; source and destination cannot match | Synthetic Test |
| **TC-04** | `INCOME` | `5000000` | Category: `CAT-INC-01`, Account: `ACC-002` | Record persisted; balance increments by 5,000,000 | Synthetic Test |

---

## 5. Submission & IndexedDB Persistence Contract

- **Target Store:** `transactions`
- **Schema Shape:**
  ```typescript
  interface StoredTransaction {
    id?: number;              // Auto-increment primary key
    type: "EXPENSE" | "INCOME" | "TRANSFER";
    amount: number;           // Integer Toman (BR-001)
    date: string;             // Neutral UTC ISO-8601 or YYYY-MM-DD
    categoryId?: string;      // null for transfers
    accountId: string;        // Account or Source Account
    destinationAccountId?: string; // Only for transfers
    description: string;
    createdAt: number;        // Epoch timestamp ms
  }
  ```
- **Post-Submission Reactivity:**
  - Active modal closes (`STATE-002` -> `STATE-001`).
  - Dashboard hooks trigger indexedDB reactive query refresh.
  - Metrics cards (Total Expense, Income, Balance) re-render immediately with zero page reload.

