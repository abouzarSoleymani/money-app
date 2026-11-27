# 💾 معماری ذخیره‌سازی محلی و ساختار داده‌ها (Client State & Storage Schema)

> **طراحی معماری:** ۱۰۰٪ Local-First و Zero-Knowledge  
> **موتور ذخیره‌سازی:** IndexedDB (`dakhl-db` یا `rizkharj-db`)

---

## ۱. ساختار وضعیت ریشه (Root State Schema — `meta.v = 7`)

```typescript
export interface RizKharjRootState {
  meta: {
    v: 7;                           // نسخه ساختار داده
    firstUse: number;               // تایم‌استمپ میلی‌ثانیه اولین اجرا
    updatedAt: number;              // تایم‌استمپ میلی‌ثانیه آخرین تراکنش/تغییر
    settings: AppSettings;
    categories: CategoryItem[];
    accounts: AccountItem[];
    budgets: Record<string, number>; // سقف بودجه به تفکیک شناسه دسته (catId)
    recurring: RecurringRule[];     // قواعد تراکنش‌های دوره‌ای
    people: PersonItem[];           // طرف‌حساب‌های بدهی و طلب
    goals: SavingsGoal[];           // اهداف پس‌انداز
    sampleSeeded: boolean;          // ثبت اولیه داده‌های دمو
  };
  tx: Record<string, MonthTxContainer>; // کلید: شناسه ماه شمسی مانند "1405-08" یا میلادی "2026-11"
}

export interface AppSettings {
  lang: 'fa' | 'en';
  currency: string;                 // واحد پیش‌فرض: 'IRT' (تومان)
  calendar: 'jalali' | 'gregorian';
  budget: number;                   // بودجه کل ماهانه (صفر = نامحدود)
  rates: Record<string, number>;    // برابری ارزها با ارز پایه (USD, EUR, Gold)
  pin: string;                      // پین ۴ رقمی ورود (اختیاری)
  theme: 'system' | 'light' | 'dark';
}
```

---

## ۲. مدل‌های موجودیت‌ها (Entities)

### الف) حساب مالی (AccountItem)
* `id`: شناسه با پیشوند `a_` + عدد یکتا
* `name`: عنوان حساب (مانند «بانک ملت» یا «کیف پول نقدی»)
* `type`: نوع حساب (`bank`, `cash`, `card`, `savings`, `invest`)
* `initial`: مانده اول دوره (می‌تواند منفی باشد)
* `currency`: واحد پولی (پیش‌فرض `'IRT'`)

### ب) دسته‌بندی (CategoryItem)
* `id`: دسته‌های پیش‌فرض (`food`, `home`, `trans`, ...) یا سفارشی (`c_...`)
* `fa` / `en`: عنوان دوزبانه
* `type`: نوع دسته (`expense` یا `income`)
* `icon`: نام آیکون Lucide
* `color`: اندیس رنگ پالت

### ج) تراکنش (TransactionItem)
* `id`: شناسه با پیشوند `tx_`
* `type`: نوع تراکنش (`expense`, `income`, `transfer`)
* `amount`: مبلغ تراکنش به واحد حساب مبدأ (عدد صحیح بدون ممیز شناور)
* `date`: تاریخ با فرمت استاندارد `YYYY-MM-DD`
* `note`: شرح تراکنش

