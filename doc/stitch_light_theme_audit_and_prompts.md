# ☀️ ممیزی جامع تم روشن و بسته‌های پرامپت اختصاصی برای Google Stitch
## Complete Light Mode UI Audit & Production Prompts for «حساب کتاب» (HesabKetab)

این سند با ممیزی کامل تمامی صفحات، ویجت‌ها، شیت‌ها و دیالوگ‌های اپلیکیشن فلاتر «حساب کتاب» تهیه شده است. برای هر المان که نیاز به رندر و طراحی تم روشن دارد، پرامپت مستقل و مهندسی‌شده بر اساس استانداردهای روز Google Stitch، اپل (iOS HIG) و نئوبانک‌های مدرن (Revolut / N26) آماده شده است.

---

## ۱. فهرست ممیزی بخش‌هایی که نیاز به تم روشن استاندارد دارند (Audit Summary)

| ردیف | بخش / کامپوننت | وضعیت فعلی | الزامات بازطراحی تم روشن (Light Mode) |
| :--- | :--- | :--- | :--- |
| **۱** | **نوار ناوبری پایین (Bottom Nav Bar & FAB)** | در حالت لایت با پس‌زمینه تیره رندر می‌شد | زمینه شیشه‌ای سفید مات (`#FFFFFF` یا `rgba(255,255,255,0.95)` با بلور)، حاشیه خاکستری محو (`#E2E8F0`)، آیکون‌های خاکستری ملایم (`#64748B`) و آیکون فعال سبز زمردی (`#0D9488`). دکمه وسط شناور با گرادیان زمردی. |
| **۲** | **کشوی ثبت حساب جدید (New Account Sheet)** | متون و برچسب‌های رنگی تیره هاردکد داشتند | پس‌زمینه کارت سفید عاجی، انتخابگر کارت‌های شتاب ایرانی (بلو، ملت، سامان) با رنگ‌های پاستلی و حاشیه نازک، سوئیچ مینیمال. |
| **۳** | **جدول استهلاک اقساط وام (Amortization Schedule)** | سطرها و هدر تفکیک بصری کافی نداشت | هدر ۳ کارته سفید شامل (کل وام، سود، کل بازپرداخت)، سطرهای شیک همراه با تاریخ سررسید، و بج‌های رنگی (سبز: پرداخت‌شده، بنفش: قسط جاری، خاکستری: در انتظار). |
| **۴** | **کارت پشتیبان‌گیری گوگل درایو (Google Drive Card)** | ظاهر ساده بدون المان‌های اکانت و وضعیت | کارت تمیز سفید با حاشیه لایت، نشانگر وضعیت اکانت جیمیل، پوشه ذخیره با آیکون درایو، دو دکمه کپسولی «پشتیبان‌گیری» و «بازیابی». |
| **۵** | **پد امنیتی و پین‌کد (Tactile PIN Keypad)** | کلیدها برای دارک مد بهینه‌تر بودند | کلیدهای لمسی گرد سفید با سایه نرم ارگانیک، ۴ دایره توخالی که با ارقام زمردی پر می‌شوند، و دکمه اسکن اثر انگشت / فیس‌آیدی. |
| **۶** | **کشوی ثبت هدف پس‌انداز و دارایی‌ها (Goals & Assets)** | کنتراست متون در لایت مد نیاز به غنای بیشتر داشت | آیکون‌های پاستلی طلایی/فیروزه‌ای روی کارت‌های روشن با اسلایدرهای روان پیشرفت. |

---

## ۲. پکیج‌های پرامپت اختصاصی جهت کپی در Google Stitch

### پرامپت ۱: نوار ناوبری پایینی و فلوتینگ باتن (Bottom Navigation Bar & Docked FAB)
```text
"Design an ultra-clean, modern mobile fintech Bottom Navigation Bar in Light Mode for an Iranian personal finance app named 'حساب کتاب'.
Canvas: #F4F6F9 (soft alabaster).
Navigation Bar: Floating docked BottomAppBar with a smooth circular center notch. Background is pure frosted white (rgba(255, 255, 255, 0.95) with subtle backdrop blur), top hairline border in soft slate (#E2E8F0), and soft ambient shadow (0px -4px 18px rgba(15, 23, 42, 0.05)).
Center Floating Action Button: Circular emerald green (#0D9488) button with a crisp white '+' icon, elevated with a subtle teal glow.
Tabs (4 items with Persian RTL labels):
1. داشبورد (Dashboard) - active state with emerald green icon and bold label (#0D9488) on a soft mint capsule background (#CCFBF1).
2. تراکنش‌ها (Transactions) - inactive state in muted slate (#64748B).
3. تحلیل (Analytics) - inactive state in muted slate (#64748B).
4. تنظیمات (Settings) - inactive state in muted slate (#64748B).
Typography: Modern Persian typography (Vazirmatn) with crisp 11px labels."
```

---

### پرامپت ۲: کشوی ثبت حساب و کارت بانکی شتاب (New Account & Bank Card Sheet)
```text
"Design a sleek Light Mode Bottom Sheet modal for opening a new bank account or debit card in an Iranian accounting app ('حساب کتاب').
Sheet properties: 28px rounded top corners, pure white surface (#FFFFFF), subtle gray drag handle (#CBD5E1).
Header: Emerald icon badge with title 'افتتاح و ثبت حساب جدید' in deep charcoal (#0F172A).
Input fields:
1. Account Title: Soft elevated background (#F8FAFC) with 1px border (#E2E8F0), label 'نام حساب (مثلاً بانک سامان، بلوکارت)'.
2. Initial Balance: Large monetary input with Persian commas (مثلاً: ۲۵,۰۰۰,۰۰۰ تومان).
3. Card Number & Bank Picker: Horizontal row of Iranian debit card previews (Blu Bank neon card, Mellat red card, Saman blue card) with masked digits (۶۲۱۹-****-****-****).
4. Color selector: 6 vibrant entity color circles with a smooth white border on selected item.
5. 'Include in Total Net Worth' toggle switch in active emerald green.
Bottom CTA: Full-width vibrant emerald button (#0D9488) with white bold text 'ذخیره و ایجاد حساب'."
```

---

### پرامپت ۳: مودال جدول استهلاک وام با سررسید اقساط (Amortization Schedule Modal)
```text
"Design an advanced Light Mode Loan Amortization Schedule modal sheet for a mobile fintech application.
Background: Crisp white (#FFFFFF) with porcelain card containers (#F8FAFC).
Top Section: 3-column financial summary card:
- اصل وام (Principal): ۱۰۰,۰۰۰,۰۰۰ تومان in bold slate (#0F172A).
- مجموع سود (Total Interest): ۳۰,۰۰۰,۰۰۰ تومان in warm coral (#E11D48).
- کل بازپرداخت (Total Repayment): ۱۳۰,۰۰۰,۰۰۰ تومان in emerald (#0D9488).
Progress Indicator: Pill badge showing 'قسط ۱۲ از ۳۶ پرداخت‌شده' (33% completed).
Schedule List Rows:
- Row 1 (Paid installment): Checkmark badge in emerald green, 'قسط ۱', exact Jalali due date (۱۴۰۳/۰۸/۰۵), principal and interest breakdown ('اصل: ۲,۵۰۰,۰۰۰ | سود: ۵۰۰,۰۰۰'), remaining balance badge ('مانده: ۹۷,۵۰۰,۰۰۰ تومان').
- Row 2 (Current due installment): Highlighted with royal violet border (#6366F1), 'قسط جاری' chip, glowing calendar icon.
- Row 3 (Upcoming installment): Muted slate labels with 'در انتظار سررسید' status.
Clean divider lines (#E2E8F0), Persian RTL layout, crisp high-contrast fintech aesthetic."
```

---

### پرامپت ۴: بخش پشتیبان‌گیری ابری گوگل درایو (Google Drive Cloud Backup Card)
```text
"Design an elegant Google Drive Cloud Sync section inside the Light Mode settings of a mobile accounting app.
Container: Rounded white card (#FFFFFF) with a 1px soft border (#E2E8F0) and organic shadow.
Header: Google Drive official colored cloud icon, headline 'پشتیبان‌گیری در گوگل درایو', subtitle 'همگام‌سازی امن و خودکار فایل‌های رمزنگاری‌شده'.
Account Connection Card:
- Soft blue-gray capsule container (#F0F7FF).
- Status: Green checkmark with linked email 'user@gmail.com' and a 'تغییر / قطع' text button.
- Storage folder indicator: Folder icon with label 'مسیر: Google Drive > HesabKetab_Backups'.
Sync Frequency: Dropdown selector (روزانه / هفتگی / ماهانه / غیرفعال) with a clean chevron.
Status Log: Last backup timestamp ('امروز - ۱۴:۳۰') and SHA-256 integrity security hash badge in monospace font.
Action Buttons:
- Primary button: Solid sky blue (#2563EB) 'پشتیبان‌گیری هم‌اکنون' with upload cloud icon.
- Secondary button: Outlined emerald (#0D9488) 'بازیابی از درایو' with download icon."
```

---

### پرامپت ۵: پرده امنیتی و صفحه قفل پین‌کد لمسی (Tactile PIN & Biometric Screen)
```text
"Design an ultra-minimalist, secure Light Mode PIN Lock screen for an Iranian personal finance app.
Canvas: Soft alabaster gradient (#F8FAFC to #EFF6FF).
Top Section: Sleek monogram 'ح‌ک' in emerald green, headline 'ورود به حساب کتاب', subtitle 'رمز عبور ۴ رقمی خود را وارد نمایید'.
PIN Indicator: 4 circular dots in the center. Unfilled dots have a 2px slate border (#CBD5E1); entered digits animate into filled glowing emerald green circles (#0D9488).
Keypad: 3x4 grid of rounded square tactile keys (numbers 1-9 in Persian digits ۱-۹, bottom row: Biometric Fingerprint icon, digit 0, and Backspace icon).
Key appearance: Pure white buttons with 1px border (#E2E8F0), soft thumb-press shadow, and bold slate numerals (#0F172A).
RTL Persian orientation, zero clutter, bank-grade aesthetic."
```
