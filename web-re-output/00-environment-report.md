# 🌐 گزارش محیط و آمادگی فاز WRE-0 (Environment & Tooling Readiness Report)

> **نسخه استاندارد:** Web Reverse Engineering Protocol `v2.2.0` / Core Gov `v3.1.2`  
> **شناسه پروژه:** سامانه ریزخرج (RizKharj)  
> **آدرس مرجع (Target URL):** `https://rizkharj.com/app/?lang=fa`  
> **طبقه‌بندی محیط (Environment Class):** `PRODUCTION` (استقرار روی لایه توزیع Cloudflare)  
> **تاریخ بررسی:** ۲۲ نوامبر ۲۰۲۶ (۲ آذر ۱۴۰۵)

---

## ۱. نتایج عیب‌یابی و پروب خودکار (Diagnostic Probes)

### ۱.۱. وضعیت ولیدیتورها و اسکیماها (`test_web_validators.py`)
* **تعداد تست‌های اجرا شده:** ۲۹ تست خودکار (شامل سناریوهای مثبت، منفی، تشخیص تقلب و اعتبارسنجی اسکیماها)
* **نتیجه:** **`PASS` (۲۹ از ۲۹ تست با موفقیت کامل پاس شدند در ۷.۲۲ ثانیه)**

### ۱.۲. بررسی ابزارهای اصلی و هسته پلتفرم
* **Python Runtime:** `3.13.1` (سازگار)
* **jsonschema Library:** `4.26.0` (سازگار)
* **Node.js:** `v24.11.0` (سازگار)
* **npm:** `11.6.1` (سازگار)
* **Git:** `2.39.3` (سازگار)
* **فایل‌های حاکمیتی (Governance):** ۱۰۰٪ موجود و معتبر (`START-HERE.md`, `SOUL.md`, `AGENTS.md`, `WEB-REVERSE-ENGINEERING-PROTOCOL.md`, `INDEPENDENT-ADVERSARIAL-AUDIT.md`, `web-general.md`, `web-bilingual-rtl-pixel.md`)
* **فایل‌های اسکیما و ماشین گیت:** ۱۰۰٪ موجود و معتبر (۱۰ فایل اسکریپت و اسکیما در `scripts/` و `web-re-output/evidence/`)

---

## ۲. رصد اولیه و غیرمخرب HTTP (Read-Only Reconnaissance)

| منبع | آدرس کامل | کد وضعیت | Content-Type | سرور میزبان |
| :--- | :--- | :---: | :--- | :--- |
| **سند اصلی اپلیکیشن** | `https://rizkharj.com/app/?lang=fa` | `200 OK` | `text/html; charset=utf-8` | Cloudflare |
| **فایل قوانین خزش** | `https://rizkharj.com/robots.txt` | `200 OK` | `text/plain; charset=utf-8` | Cloudflare |
| **نقشه سایت** | `https://rizkharj.com/sitemap.xml` | `200 OK` | `application/xml` | Cloudflare |

### نکات کشف‌شده در بررسی استاتیک:
1. **معماری Zero-Knowledge & Local-First:** کلیه داده‌های مالی و تراکنش‌ها در کلاینت (IndexedDB) ذخیره می‌شوند و هیچ تراکنش یا موجودی به بک‌اند ارسال نمی‌گردد.
2. **App Shell یکپارچه:** کدهای اصلی JS و CSS درون یک سند استاتیک کش‌شده در Service Worker تحویل می‌شوند.

---

## ۳. مرزهای مجوزدهی اتمیک وب (`AUTH-XXX`)

به دلیل طبقه‌بندی محیط به عنوان `PRODUCTION`:
* **قانون عدم جهش:** هرگونه درخواست `POST`، `PUT`، `PATCH` یا `DELETE` به دامنه پروداکشن اکیداً مسدود (`BLOCKED`) است.
* **مرز خزش:** خزش و تصویربرداری منحصراً به مبدأ `https://rizkharj.com` و زیرمسیر `/app/*` محدود است؛ لینک‌های خارجی پیگیری نمی‌شوند.
* **نرخ درخواست مجاز:** حداکثر ۱۰ درخواست در دقیقه برای جلوگیری از هرگونه بار اضافه روی CDN.

```json
{
  "auth_id": "AUTH-001",
  "origin": "https://rizkharj.com",
  "allowed_methods": ["GET", "HEAD"],
  "blocked_methods": ["POST", "PUT", "PATCH", "DELETE"],
  "rate_limit_rpm": 10,
  "environment": "PRODUCTION",
  "notes": "ReadOnly passive & Playwright browser interaction on client state"
}
```

---

## ۴. موانع شناسایی‌شده در حالت مرورگر تعاملی (`--require-browser`)

اجرای دستور با فلگ الزامی مرورگر (`--require-browser`) موانع زیر را برای راه‌اندازی خزش زنده و استخراج اسکرین‌شات‌ها مشخص کرد:

| ردیف | نام مؤلفه | وضعیت | اقدام لازم جهت رفع مسدودی |
| :---: | :--- | :---: | :--- |
| ۱ | پکیج `@playwright/test` | ❌ نصب نشده در `node_modules` | اجرای `npm install` |
| ۲ | پکیج `@axe-core/playwright` | ❌ نصب نشده در `node_modules` | اجرای `npm install` |
| ۳ | پکیج‌های `pixelmatch` و `pngjs` | ❌ نصب نشده در `node_modules` | اجرای `npm install` |
| ۴ | باینری مرورگر Chromium | ❌ نصب نشده در سیستم | اجرای `npm run playwright:install` |

---

## ۵. نتیجه و گیت خروج فاز WRE-0

* **وضعیت حاکمیت و ولیدیتورها:** `PASS`
* **وضعیت آمادگی مرورگر تعاملی:** `BLOCKED_BROWSER_REQUIRED` (نیازمند نصب پکیج‌های npm و کرومیوم)
* **گام بعدی:** نصب وابستگی‌های فوق، سپس تأیید ورود به فاز WRE-1.

