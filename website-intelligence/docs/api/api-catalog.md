# 📡 مانیفست و قرارداد API (API Catalog)

> **توجه معماری:** سامانه ریزخرج به عنوان یک اپلیکیشن **Local-First Zero-Knowledge**، هیچ داده‌ی مالی را به سرور ابری ارسال نمی‌کند. APIهای سامانه به دو دسته زیر تقسیم می‌شوند:

### ۱. APIهای درون‌برنامه‌ای کلاینت (Client-Side IndexedDB Contracts):
- `db.transactions.add(txRecord)`
- `db.accounts.put(accountRecord)`
- `db.categories.getAll()`
- `db.budgets.calculateMonthly(year, month)`

### ۲. دارایی‌های استاتیک سرور:
- `GET /manifest.json` (وب مانیفست PWA)
- `GET /sw.js` (سرویس ورکر برای کش آفلاین)
- `GET /icons/*` (آیکون‌های گرافیکی و آیکون‌های وکتور SVG)
