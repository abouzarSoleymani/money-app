# 🔄 بازسازی جریان‌های کاربری اصلی (User Flows)

```mermaid
sequenceDiagram
    autonumber
    actor User as کاربر
    participant UI as رابط کاربری (UI)
    participant Engine as موتور اعتبارسنجی
    participant Storage as پایگاه محلی (IndexedDB)

    User->>UI: کلیک بر روی دکمه تراکنش جدید (FAB / New Tx)
    UI->>User: نمایش BottomSheet فرم ثبت تراکنش
    User->>UI: انتخاب نوع هزینه و وارد کردن مبلغ (مثلاً ۴۵۰,۰۰۰ تومان)
    User->>UI: انتخاب دسته‌بندی خوراکی و حساب بانکی
    User->>UI: تایید و فشردن ثبت
    UI->>Engine: اعتبارسنجی صحت مبلغ و تاریخ شمسی
    Engine-->>UI: تایید اعتبار
    UI->>Storage: ذخیره رکورد تراکنش در IndexedDB
    Storage-->>UI: تایید درج و به‌روزرسانی مانده حساب
    UI->>User: بستن فرم، صدای موفقیت و به‌روزرسانی ویجت‌های داشبورد
```
