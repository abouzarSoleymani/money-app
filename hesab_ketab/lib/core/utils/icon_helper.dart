import 'package:flutter/material.dart';

class IconLibraryEntry {
  final IconData icon;
  final String categoryFa;
  final String keywords;

  const IconLibraryEntry({
    required this.icon,
    required this.categoryFa,
    required this.keywords,
  });

  int get codePoint => icon.codePoint;
}

class IconHelper {
  static const List<IconLibraryEntry> library = [
    // خانه و قبوض (Housing & Utilities)
    IconLibraryEntry(icon: Icons.home_rounded, categoryFa: 'خانه', keywords: 'خانه مسکن اجاره home house rent'),
    IconLibraryEntry(icon: Icons.vpn_key_rounded, categoryFa: 'خانه', keywords: 'کلید اجاره رهن key rent'),
    IconLibraryEntry(icon: Icons.apartment_rounded, categoryFa: 'خانه', keywords: 'آپارتمان ساختمان شارژ apartment building'),
    IconLibraryEntry(icon: Icons.chair_rounded, categoryFa: 'خانه', keywords: 'مبلمان دکور اثاثیه furniture chair'),
    IconLibraryEntry(icon: Icons.bed_rounded, categoryFa: 'خانه', keywords: 'تخت خواب اتاق bed'),
    IconLibraryEntry(icon: Icons.kitchen_rounded, categoryFa: 'خانه', keywords: 'آشپزخانه یخچال لوازم kitchen'),
    IconLibraryEntry(icon: Icons.cleaning_services_rounded, categoryFa: 'خانه', keywords: 'نظافت شوینده cleaning'),
    IconLibraryEntry(icon: Icons.build_rounded, categoryFa: 'خانه', keywords: 'تعمیر ابزار فنی repair tools'),
    IconLibraryEntry(icon: Icons.water_drop_rounded, categoryFa: 'خانه', keywords: 'آب قبض water bill'),
    IconLibraryEntry(icon: Icons.bolt_rounded, categoryFa: 'خانه', keywords: 'برق انرژی قبض electricity power'),
    IconLibraryEntry(icon: Icons.local_fire_department_rounded, categoryFa: 'خانه', keywords: 'گاز گرمایش gas heating'),
    IconLibraryEntry(icon: Icons.wifi_rounded, categoryFa: 'خانه', keywords: 'اینترنت وایفای مودم internet wifi'),
    IconLibraryEntry(icon: Icons.phone_android_rounded, categoryFa: 'خانه', keywords: 'موبایل شارژ تلفن phone mobile'),
    IconLibraryEntry(icon: Icons.tv_rounded, categoryFa: 'خانه', keywords: 'تلویزیون اشتراک tv'),

    // خوراک و کافه (Food & Dining)
    IconLibraryEntry(icon: Icons.restaurant_rounded, categoryFa: 'خوراک', keywords: 'رستوران غذا ناهار شام restaurant food'),
    IconLibraryEntry(icon: Icons.shopping_basket_rounded, categoryFa: 'خوراک', keywords: 'سبد خرید سوپرمارکت میوه grocery basket'),
    IconLibraryEntry(icon: Icons.shopping_cart_rounded, categoryFa: 'خوراک', keywords: 'سوپرمارکت خرید روزانه cart supermarket'),
    IconLibraryEntry(icon: Icons.restaurant_menu_rounded, categoryFa: 'خوراک', keywords: 'منو آشپزی غذا menu'),
    IconLibraryEntry(icon: Icons.local_cafe_rounded, categoryFa: 'خوراک', keywords: 'کافه قهوه چای cafe coffee'),
    IconLibraryEntry(icon: Icons.bakery_dining_rounded, categoryFa: 'خوراک', keywords: 'نانوایی شیرینی کیک bakery bread'),
    IconLibraryEntry(icon: Icons.fastfood_rounded, categoryFa: 'خوراک', keywords: 'فست فود پیتزا برگر fastfood'),
    IconLibraryEntry(icon: Icons.local_pizza_rounded, categoryFa: 'خوراک', keywords: 'پیتزا غذا pizza'),
    IconLibraryEntry(icon: Icons.icecream_rounded, categoryFa: 'خوراک', keywords: 'بستنی دسر icecream'),
    IconLibraryEntry(icon: Icons.liquor_rounded, categoryFa: 'خوراک', keywords: 'نوشیدنی آبمیوه drink'),
    IconLibraryEntry(icon: Icons.ramen_dining_rounded, categoryFa: 'خوراک', keywords: 'غذا سوپ نودل dining'),
    IconLibraryEntry(icon: Icons.delivery_dining_rounded, categoryFa: 'خوراک', keywords: 'پیک سفارش غذا delivery'),

    // حمل‌ونقل و سفر (Transport & Travel)
    IconLibraryEntry(icon: Icons.directions_car_rounded, categoryFa: 'حمل‌ونقل', keywords: 'خودرو ماشین اسنپ تپسی car'),
    IconLibraryEntry(icon: Icons.local_gas_station_rounded, categoryFa: 'حمل‌ونقل', keywords: 'بنزین سوخت پمپ gas fuel'),
    IconLibraryEntry(icon: Icons.directions_bus_rounded, categoryFa: 'حمل‌ونقل', keywords: 'اتوبوس مترو تاکسی bus transit'),
    IconLibraryEntry(icon: Icons.directions_subway_rounded, categoryFa: 'حمل‌ونقل', keywords: 'مترو قطار subway train'),
    IconLibraryEntry(icon: Icons.local_taxi_rounded, categoryFa: 'حمل‌ونقل', keywords: 'تاکسی اسنپ تپسی taxi'),
    IconLibraryEntry(icon: Icons.two_wheeler_rounded, categoryFa: 'حمل‌ونقل', keywords: 'موتور دوچرخه bike motorcycle'),
    IconLibraryEntry(icon: Icons.local_parking_rounded, categoryFa: 'حمل‌ونقل', keywords: 'پارکینگ عوارض parking'),
    IconLibraryEntry(icon: Icons.car_repair_rounded, categoryFa: 'حمل‌ونقل', keywords: 'تعمیرگاه سرویس ماشین car repair'),
    IconLibraryEntry(icon: Icons.car_crash_rounded, categoryFa: 'حمل‌ونقل', keywords: 'تصادف بیمه خودرو crash'),
    IconLibraryEntry(icon: Icons.flight_rounded, categoryFa: 'سفر', keywords: 'هواپیما پرواز بلیط سفر flight travel'),
    IconLibraryEntry(icon: Icons.hotel_rounded, categoryFa: 'سفر', keywords: 'هتل اقامت مسافرت hotel'),
    IconLibraryEntry(icon: Icons.luggage_rounded, categoryFa: 'سفر', keywords: 'چمدان سفر گردش luggage'),
    IconLibraryEntry(icon: Icons.beach_access_rounded, categoryFa: 'سفر', keywords: 'تفریح ساحل تعطیلات beach'),

    // خرید، پوشاک و زیبایی (Shopping & Fashion)
    IconLibraryEntry(icon: Icons.shopping_bag_rounded, categoryFa: 'خرید', keywords: 'خرید کیسه پاساژ shopping bag'),
    IconLibraryEntry(icon: Icons.checkroom_rounded, categoryFa: 'خرید', keywords: 'پوشاک لباس کفش مد clothes fashion'),
    IconLibraryEntry(icon: Icons.watch_rounded, categoryFa: 'خرید', keywords: 'ساعت اکسسوری watch'),
    IconLibraryEntry(icon: Icons.diamond_rounded, categoryFa: 'خرید', keywords: 'طلا جواهر الماس زینتی gold diamond'),
    IconLibraryEntry(icon: Icons.face_retouching_natural_rounded, categoryFa: 'خرید', keywords: 'آرایش بهداشتی زیبایی beauty'),
    IconLibraryEntry(icon: Icons.content_cut_rounded, categoryFa: 'خرید', keywords: 'آرایشگاه پیرایش haircut salon'),
    IconLibraryEntry(icon: Icons.local_laundry_service_rounded, categoryFa: 'خرید', keywords: 'خشکشویی لباسشویی laundry'),
    IconLibraryEntry(icon: Icons.storefront_rounded, categoryFa: 'خرید', keywords: 'فروشگاه مغازه store shop'),

    // سلامت و ورزش (Health & Fitness)
    IconLibraryEntry(icon: Icons.medical_services_rounded, categoryFa: 'سلامت', keywords: 'پزشک درمان بیمارستان medical health'),
    IconLibraryEntry(icon: Icons.medication_rounded, categoryFa: 'سلامت', keywords: 'دارو داروخانه قرص medicine pharmacy'),
    IconLibraryEntry(icon: Icons.local_hospital_rounded, categoryFa: 'سلامت', keywords: 'بیمارستان اورژانس hospital'),
    IconLibraryEntry(icon: Icons.favorite_rounded, categoryFa: 'سلامت', keywords: 'سلامت قلب مراقبت heart health'),
    IconLibraryEntry(icon: Icons.psychology_rounded, categoryFa: 'سلامت', keywords: 'روانشناسی مشاوره ذهن psychology'),
    IconLibraryEntry(icon: Icons.fitness_center_rounded, categoryFa: 'ورزش', keywords: 'باشگاه ورزش بدنسازی gym fitness'),
    IconLibraryEntry(icon: Icons.directions_run_rounded, categoryFa: 'ورزش', keywords: 'دویدن ورزش پیاده‌روی run sport'),
    IconLibraryEntry(icon: Icons.pool_rounded, categoryFa: 'ورزش', keywords: 'استخر شنا pool swim'),
    IconLibraryEntry(icon: Icons.sports_soccer_rounded, categoryFa: 'ورزش', keywords: 'فوتبال ورزش توپ soccer'),

    // آموزش، کار و دیجیتال (Education, Work & Tech)
    IconLibraryEntry(icon: Icons.school_rounded, categoryFa: 'آموزش', keywords: 'آموزش دانشگاه کلاس شهریه school education'),
    IconLibraryEntry(icon: Icons.menu_book_rounded, categoryFa: 'آموزش', keywords: 'کتاب مطالعه جزوه book'),
    IconLibraryEntry(icon: Icons.laptop_mac_rounded, categoryFa: 'کار و فناوری', keywords: 'لپتاپ کار فریلنس کامپیوتر laptop work'),
    IconLibraryEntry(icon: Icons.work_rounded, categoryFa: 'کار و فناوری', keywords: 'کار شغل دفتر کار work job office'),
    IconLibraryEntry(icon: Icons.devices_rounded, categoryFa: 'کار و فناوری', keywords: 'دیجیتال گجت تبلت devices tech'),
    IconLibraryEntry(icon: Icons.headphones_rounded, categoryFa: 'کار و فناوری', keywords: 'هدفون موسیقی صدا headphones'),
    IconLibraryEntry(icon: Icons.camera_alt_rounded, categoryFa: 'کار و فناوری', keywords: 'دوربین عکاسی camera'),
    IconLibraryEntry(icon: Icons.print_rounded, categoryFa: 'کار و فناوری', keywords: 'پرینت چاپ اداری print'),
    IconLibraryEntry(icon: Icons.cloud_rounded, categoryFa: 'کار و فناوری', keywords: 'سرویس ابری اشتراک cloud'),
    IconLibraryEntry(icon: Icons.code_rounded, categoryFa: 'کار و فناوری', keywords: 'برنامه‌نویسی نرم‌افزار code software'),

    // سرگرمی و خانواده (Entertainment & Family)
    IconLibraryEntry(icon: Icons.sports_esports_rounded, categoryFa: 'سرگرمی', keywords: 'بازی گیم سرگرمی game'),
    IconLibraryEntry(icon: Icons.movie_rounded, categoryFa: 'سرگرمی', keywords: 'سینما فیلم اشتراک movie cinema'),
    IconLibraryEntry(icon: Icons.music_note_rounded, categoryFa: 'سرگرمی', keywords: 'موسیقی کنسرت آهنگ music'),
    IconLibraryEntry(icon: Icons.theater_comedy_rounded, categoryFa: 'سرگرمی', keywords: 'تئاتر نمایش سرگرمی theater'),
    IconLibraryEntry(icon: Icons.child_care_rounded, categoryFa: 'خانواده', keywords: 'کودک بچه مهدکودک پوشک child baby'),
    IconLibraryEntry(icon: Icons.toys_rounded, categoryFa: 'خانواده', keywords: 'اسباب‌بازی کودک toys'),
    IconLibraryEntry(icon: Icons.pets_rounded, categoryFa: 'خانواده', keywords: 'حیوان خانگی پت دامپزشکی pet'),
    IconLibraryEntry(icon: Icons.celebration_rounded, categoryFa: 'خانواده', keywords: 'جشن تولد مهمانی party'),
    IconLibraryEntry(icon: Icons.card_giftcard_rounded, categoryFa: 'خانواده', keywords: 'هدیه کادو کمک gift'),
    IconLibraryEntry(icon: Icons.volunteer_activism_rounded, categoryFa: 'خانواده', keywords: 'خیریه صدقه کمک charity'),

    // مالی، بانک، وام و درآمد (Finance, Bank & Income)
    IconLibraryEntry(icon: Icons.account_balance_rounded, categoryFa: 'مالی', keywords: 'بانک مالیات عوارض قسط bank tax'),
    IconLibraryEntry(icon: Icons.account_balance_wallet_rounded, categoryFa: 'مالی', keywords: 'کیف پول حقوق درآمد wallet salary'),
    IconLibraryEntry(icon: Icons.credit_card_rounded, categoryFa: 'مالی', keywords: 'کارت بانکی پرداخت card'),
    IconLibraryEntry(icon: Icons.payments_rounded, categoryFa: 'مالی', keywords: 'پول نقد پرداخت cash payment'),
    IconLibraryEntry(icon: Icons.savings_rounded, categoryFa: 'مالی', keywords: 'پس‌انداز قلک ذخیره savings'),
    IconLibraryEntry(icon: Icons.handshake_rounded, categoryFa: 'مالی', keywords: 'وام قسط بدهی طلب loan debt'),
    IconLibraryEntry(icon: Icons.receipt_long_rounded, categoryFa: 'مالی', keywords: 'قبض فاکتور رسید receipt bill'),
    IconLibraryEntry(icon: Icons.receipt_rounded, categoryFa: 'مالی', keywords: 'عودت بازپرداخت فیش refund'),
    IconLibraryEntry(icon: Icons.security_rounded, categoryFa: 'مالی', keywords: 'بیمه امنیت تضمین insurance security'),
    IconLibraryEntry(icon: Icons.trending_up_rounded, categoryFa: 'مالی', keywords: 'سرمایه‌گذاری بورس سود رشد investment'),
    IconLibraryEntry(icon: Icons.currency_bitcoin_rounded, categoryFa: 'مالی', keywords: 'رمزارز ارز دیجیتال کریپتو crypto'),
    IconLibraryEntry(icon: Icons.currency_exchange_rounded, categoryFa: 'مالی', keywords: 'ارز صرافی تبدیل exchange'),
    IconLibraryEntry(icon: Icons.sell_rounded, categoryFa: 'مالی', keywords: 'فروش کالا تخفیف برچسب sale sell'),
    IconLibraryEntry(icon: Icons.percent_rounded, categoryFa: 'مالی', keywords: 'درصد سود کارمزد بهره percent'),
    IconLibraryEntry(icon: Icons.repeat_rounded, categoryFa: 'مالی', keywords: 'تکرار اشتراک ماهانه recurring'),
    IconLibraryEntry(icon: Icons.military_tech_rounded, categoryFa: 'مالی', keywords: 'پاداش جایزه هدف award bonus'),
    IconLibraryEntry(icon: Icons.star_rounded, categoryFa: 'سایر', keywords: 'ستاره ویژه مهم star'),
    IconLibraryEntry(icon: Icons.more_horiz_rounded, categoryFa: 'سایر', keywords: 'سایر متفرقه دیگر other'),
    IconLibraryEntry(icon: Icons.add_circle_outline_rounded, categoryFa: 'سایر', keywords: 'سایر افزودن جدید add other'),
    IconLibraryEntry(icon: Icons.category_rounded, categoryFa: 'سایر', keywords: 'دسته‌بندی عمومی category'),
  ];

  static final Map<int, IconData> _iconMap = {
    for (final entry in library) entry.codePoint: entry.icon,
  };

  static Map<int, IconData> get availableIcons => _iconMap;

  static IconData getIcon(int codePoint) {
    return _iconMap[codePoint] ?? Icons.category_rounded;
  }
}
