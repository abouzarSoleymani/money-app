# Form Specification: FRM-003 — Add/Edit Category and Subcategory Form

> **Form ID:** `FRM-003`  
> **Host Route:** `RTE-004` (Settings, Accounts & Backup Center)  
> **Target Store:** `categories`  
> **Golden Cases:** `GC-0011` (Happy Path Submission), `GC-0012` (Validation Error Path)

---

## 1. Field Specification Table

| Field Name | Input Type | Required | Default Value | Validation Rules | Error Code / Key |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `title` | Text Input | Yes | `""` | Non-empty string, trimmed, 1 to 40 characters | `TITLE_REQUIRED` |
| `type` | Segmented Toggle | Yes | `EXPENSE` (`هزینه`) | Must be one of `EXPENSE`, `INCOME` | `INVALID_CATEGORY_TYPE` |
| `icon` | SVG Icon Picker Grid | Yes | First icon in grid (`tag` or `shopping-cart`) | Must be a registered icon key from asset catalog | `ICON_REQUIRED` |
| `color` | Hex Color Palette Picker | Yes | Primary palette color (e.g. `#ef4444` for expense, `#10b981` for income) | Valid 7-character hex string (`^#[0-9a-fA-F]{6}$`) | `INVALID_COLOR` |
| `parent_id` | Select / Dropdown | No | `null` (Top-level category) | If present, must reference valid top-level category | `PARENT_CATEGORY_NOT_FOUND` |

---

## 2. Conditional Dependency Tree

```mermaid
graph TD
    OpenCTA["User clicks Add Category button"] --> CategoryModal["Category Form Dialog Opens"]
    CategoryModal --> TypeSelect["Select Category Type (Expense or Income)"]
    TypeSelect --> TitleInput["Enter Category Title (e.g. کافه‌رستوران)"]
    TitleInput --> IconSelect["Select Icon from SVG Grid (Food, Transport, Health, etc.)"]
    IconSelect --> ColorSelect["Select Accent Color from 12-Swatch Palette"]
    
    ColorSelect --> Validate["Validate: Title != '' && Type valid && Color hex valid"]
    Validate -->|Valid| Persist["Save to IndexedDB 'categories' store"]
    Validate -->|Invalid| InlineError["Show Inline Error: 'نام دسته‌بندی الزامی است'"]
    
    Persist --> Refresh["Update Categories Management list and FRM-001 grid icons"]
```

---

## 3. Exact Error Messages & ARIA Alerts

| Scenario | Persian Display Text (`fa-IR`) | English Display Text (`en-US`) | ARIA Live / Role |
| :--- | :--- | :--- | :--- |
| Category title is empty | `نام دسته‌بندی الزامی است` | `Category name is required` | `role="alert"` (inline) |
| Category title already exists | `دسته‌بندی با این نام قبلاً ایجاد شده است` | `A category with this name already exists` | `role="alert"` |

---

## 4. Synthetic Test Matrix & Golden Case Mapping

| Test Case | Category Title | Type | Icon | Color | Expected Outcome | Mapped Golden Case |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-CAT-01** | `کافه‌رستوران` | `EXPENSE` | `utensils` | `#ef4444` | Category persisted in IndexedDB, icon rendered in transaction forms | `GC-0011` (Happy Path) |
| **TC-CAT-02** | `""` (Empty) | `EXPENSE` | `tag` | `#ef4444` | Validation fails; field error displayed for title | `GC-0012` (Error Path) |
| **TC-CAT-03** | `حقوق و دستمزد` | `INCOME` | `wallet` | `#10b981` | Category persisted under Income category group | Synthetic Test |

---

## 5. Submission & IndexedDB Persistence Contract

- **Target Store:** `categories`
- **Schema Shape:**
  ```typescript
  interface StoredCategory {
    id: string;               // Unique slug (e.g. "cat-food")
    title: string;            // Display title (e.g. "خوراک و خرید")
    type: "EXPENSE" | "INCOME";
    icon: string;             // SVG icon symbol key
    color: string;            // Hex color code (e.g. "#ef4444")
    parentId: string | null;  // null for top-level, or parent category ID
    order: number;            // Display sorting index
    isDefault: boolean;       // Built-in categories protected from accidental deletion
  }
  ```
- **Post-Submission Reactivity:**
  - Category appears immediately in `FRM-001` icon grid.
  - Analytics donut charts in `RTE-003` reflect new category segment when transactions exist.

