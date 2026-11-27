# 🗺️ نقشه سایت و ساختار ناوبری (Site Map)

```mermaid
graph TD
    Root["🌐 RizKharj App (/app/?lang=fa)"] --> Home["🏠 پیشخوان (/home)"]
    Root --> Tx["📋 تراکنش‌ها (/tx)"]
    Root --> Reports["📊 گزارش‌ها (/reports)"]
    Root --> Settings["⚙️ تنظیمات (/settings)"]

    Home --> M_NewTx["➕ تراکنش جدید (Modal)"]
    Home --> M_AccAdd["💳 افزودن حساب (Modal)"]
    Home --> M_PersonAdd["👤 افزودن شخص (Modal)"]
    Home --> M_AssetAdd["💎 افزودن دارایی (Modal)"]
    Home --> M_GoalAdd["🎯 افزودن هدف (Modal)"]
    Home --> M_Budget["📉 تعیین بودجه ماهانه (Modal)"]

    Settings --> S_Accounts["حساب‌ها"]
    Settings --> S_Categories["دسته‌بندی‌ها"]
    Settings --> S_Security["رمز عبور و قفل"]
    Settings --> S_Backup["پشتیبان‌گیری و بازیابی"]
```
