# 🏗️ مستندات جامع معماری و بازسازی سامانه (Reconstruction Specification)

> **هدف:** ارائه راهنمای کامل جهت بازسازی مستقل سامانه ریزخرج توسط مهندسان نرم‌افزار یا عامل‌های هوش مصنوعی بدون نیاز به دسترسی به سورس‌کد اصلی.

---

## ۱. ساختار پایگاه‌داده محلی (Local Database Schema)

```sql
CREATE TABLE accounts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT NOT NULL, -- cash, bank, crypto, gold, currency
  balance REAL DEFAULT 0,
  currency TEXT DEFAULT 'IRT',
  icon TEXT,
  color TEXT
);

CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT NOT NULL, -- expense, income
  icon TEXT,
  color TEXT,
  budget_monthly REAL DEFAULT 0
);

CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  amount REAL NOT NULL,
  type TEXT NOT NULL, -- expense, income, transfer
  category_id TEXT,
  source_account_id TEXT NOT NULL,
  dest_account_id TEXT, -- for transfer
  date_jalali TEXT NOT NULL, -- e.g. "1405-08-24"
  date_timestamp INTEGER NOT NULL,
  note TEXT,
  tags TEXT
);
```

---

## ۲. روت‌ها و صفحات سامانه
- `/home`: پیشخوان مالی، خلاصه درآمد/هزینه، کارت‌های حساب، ثبت سریع
- `/tx`: فهرست تراکنش‌ها با فیلتر ماهانه تقویم جلالی
- `/reports`: تحلیل جریان نقدینگی، نمودار سهم دسته‌ها، پیش‌بینی مانده
- `/settings`: مدیریت دسته‌ها، حساب‌ها، واحد پول، رمز عبور، گرفتن بکاپ JSON/CSV
