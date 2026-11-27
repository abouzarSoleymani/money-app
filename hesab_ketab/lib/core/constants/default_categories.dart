import 'package:flutter/material.dart';

class CategoryItemDef {
  final String id;
  final String nameFa;
  final String nameEn;
  final IconData icon;
  final Color color;
  final bool isExpense;
  final String? parentId;

  const CategoryItemDef({
    required this.id,
    required this.nameFa,
    required this.nameEn,
    required this.icon,
    required this.color,
    required this.isExpense,
    this.parentId,
  });

  String getName(String lang) => (lang == 'en' && nameEn.isNotEmpty) ? nameEn : nameFa;
}

class DefaultCategories {
  /// Exactly 34 default categories matching rizkharj.com
  /// 27 expense categories (14 main + 13 sub-categories) + 7 income categories
  static const List<CategoryItemDef> expenseCategories = [
    // 1. Housing & Rent
    CategoryItemDef(
      id: 'cat_home',
      nameFa: 'خانه و اجاره',
      nameEn: 'Housing & Rent',
      icon: Icons.home_rounded,
      color: Color(0xFF7C69EF),
      isExpense: true,
    ),
    CategoryItemDef(
      id: 'cat_home_rent',
      nameFa: 'اجاره مسکن',
      nameEn: 'Rent',
      icon: Icons.vpn_key_rounded,
      color: Color(0xFF7C69EF),
      isExpense: true,
      parentId: 'cat_home',
    ),
    CategoryItemDef(
      id: 'cat_home_utils',
      nameFa: 'هزینه‌های جانبی و شارژ',
      nameEn: 'Utilities',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF7C69EF),
      isExpense: true,
      parentId: 'cat_home',
    ),
    CategoryItemDef(
      id: 'cat_home_power',
      nameFa: 'برق و انرژی',
      nameEn: 'Electricity',
      icon: Icons.bolt_rounded,
      color: Color(0xFF7C69EF),
      isExpense: true,
      parentId: 'cat_home',
    ),
    CategoryItemDef(
      id: 'cat_home_net',
      nameFa: 'اینترنت و تلفن',
      nameEn: 'Internet & Phone',
      icon: Icons.wifi_rounded,
      color: Color(0xFF7C69EF),
      isExpense: true,
      parentId: 'cat_home',
    ),
    CategoryItemDef(
      id: 'cat_home_fees',
      nameFa: 'عوارض و خدمات',
      nameEn: 'Radio, TV & Fees',
      icon: Icons.tv_rounded,
      color: Color(0xFF7C69EF),
      isExpense: true,
      parentId: 'cat_home',
    ),

    // 2. Food & Groceries
    CategoryItemDef(
      id: 'cat_food',
      nameFa: 'خوراک',
      nameEn: 'Food & Groceries',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFFF7B51),
      isExpense: true,
    ),
    CategoryItemDef(
      id: 'cat_food_groc',
      nameFa: 'خواربار و سوپرمارکت',
      nameEn: 'Groceries',
      icon: Icons.shopping_cart_rounded,
      color: Color(0xFFFF7B51),
      isExpense: true,
      parentId: 'cat_food',
    ),
    CategoryItemDef(
      id: 'cat_food_rest',
      nameFa: 'رستوران و بیرون‌بر',
      nameEn: 'Restaurant & Dining',
      icon: Icons.restaurant_menu_rounded,
      color: Color(0xFFFF7B51),
      isExpense: true,
      parentId: 'cat_food',
    ),
    CategoryItemDef(
      id: 'cat_food_cafe',
      nameFa: 'کافه و نوشیدنی',
      nameEn: 'Café & Drinks',
      icon: Icons.local_cafe_rounded,
      color: Color(0xFFFF7B51),
      isExpense: true,
      parentId: 'cat_food',
    ),

    // 3. Transport
    CategoryItemDef(
      id: 'cat_transport',
      nameFa: 'رفت‌وآمد و حمل‌ونقل',
      nameEn: 'Transportation',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF3B82F6),
      isExpense: true,
    ),
    CategoryItemDef(
      id: 'cat_tr_fuel',
      nameFa: 'بنزین و سوخت',
      nameEn: 'Fuel',
      icon: Icons.local_gas_station_rounded,
      color: Color(0xFF3B82F6),
      isExpense: true,
      parentId: 'cat_transport',
    ),
    CategoryItemDef(
      id: 'cat_tr_public',
      nameFa: 'حمل‌ونقل عمومی (مترو و اتوبوس)',
      nameEn: 'Public Transport',
      icon: Icons.directions_bus_rounded,
      color: Color(0xFF3B82F6),
      isExpense: true,
      parentId: 'cat_transport',
    ),
    CategoryItemDef(
      id: 'cat_tr_parking',
      nameFa: 'پارکینگ و عوارض',
      nameEn: 'Parking',
      icon: Icons.local_parking_rounded,
      color: Color(0xFF3B82F6),
      isExpense: true,
      parentId: 'cat_transport',
    ),

    // 4. Bills
    CategoryItemDef(
      id: 'cat_bills',
      nameFa: 'قبض‌ها',
      nameEn: 'Bills',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFE0B94A),
      isExpense: true,
    ),

    // 5. Insurance
    CategoryItemDef(
      id: 'cat_insurance',
      nameFa: 'بیمه',
      nameEn: 'Insurance',
      icon: Icons.security_rounded,
      color: Color(0xFF64748B),
      isExpense: true,
    ),
    CategoryItemDef(
      id: 'cat_ins_health',
      nameFa: 'بیمه درمانی و تکمیلی',
      nameEn: 'Health Insurance',
      icon: Icons.medical_services_rounded,
      color: Color(0xFF64748B),
      isExpense: true,
      parentId: 'cat_insurance',
    ),
    CategoryItemDef(
      id: 'cat_ins_car',
      nameFa: 'بیمه خودرو و شخص ثالث',
      nameEn: 'Car Insurance',
      icon: Icons.car_crash_rounded,
      color: Color(0xFF64748B),
      isExpense: true,
      parentId: 'cat_insurance',
    ),

    // 6. Shopping & Clothing
    CategoryItemDef(
      id: 'cat_shopping',
      nameFa: 'خرید و پوشاک',
      nameEn: 'Shopping & Clothes',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFEC4899),
      isExpense: true,
    ),

    // 7. Health & Wellness
    CategoryItemDef(
      id: 'cat_health',
      nameFa: 'سلامت و درمان',
      nameEn: 'Health & Pharmacy',
      icon: Icons.medication_rounded,
      color: Color(0xFFF43F5E),
      isExpense: true,
    ),

    // 8. Fun & Entertainment
    CategoryItemDef(
      id: 'cat_fun',
      nameFa: 'تفریح و سرگرمی',
      nameEn: 'Entertainment',
      icon: Icons.sports_esports_rounded,
      color: Color(0xFF8B5CF6),
      isExpense: true,
    ),

    // 9. Education
    CategoryItemDef(
      id: 'cat_education',
      nameFa: 'آموزش و کتاب',
      nameEn: 'Education & Books',
      icon: Icons.school_rounded,
      color: Color(0xFF00CEC9),
      isExpense: true,
    ),

    // 10. Subscriptions
    CategoryItemDef(
      id: 'cat_subs',
      nameFa: 'اشتراک‌ها و سرویس‌ها',
      nameEn: 'Subscriptions',
      icon: Icons.repeat_rounded,
      color: Color(0xFF8B5CF6),
      isExpense: true,
    ),

    // 11. Taxes
    CategoryItemDef(
      id: 'cat_taxes',
      nameFa: 'مالیات و عوارض',
      nameEn: 'Taxes',
      icon: Icons.account_balance_rounded,
      color: Color(0xFFD97706),
      isExpense: true,
    ),

    // 12. Loans
    CategoryItemDef(
      id: 'cat_loan',
      nameFa: 'قسط و وام',
      nameEn: 'Loans & Repayments',
      icon: Icons.handshake_rounded,
      color: Color(0xFF4F46E5),
      isExpense: true,
    ),

    // 13. Gifts & Charity
    CategoryItemDef(
      id: 'cat_gift',
      nameFa: 'هدیه و کمک',
      nameEn: 'Gifts & Charity',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFF10B981),
      isExpense: true,
    ),

    // 14. Other Expenses
    CategoryItemDef(
      id: 'cat_other_exp',
      nameFa: 'سایر هزینه‌ها',
      nameEn: 'Other Expenses',
      icon: Icons.more_horiz_rounded,
      color: Color(0xFF94A3B8),
      isExpense: true,
    ),
  ];

  static const List<CategoryItemDef> incomeCategories = [
    // 15. Salary
    CategoryItemDef(
      id: 'cat_salary',
      nameFa: 'حقوق و دستمزد',
      nameEn: 'Salary & Wages',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFF3FBC99),
      isExpense: false,
    ),

    // 16. Freelance
    CategoryItemDef(
      id: 'cat_freelance',
      nameFa: 'پروژه و فریلنس',
      nameEn: 'Freelance & Projects',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFF3B82F6),
      isExpense: false,
    ),

    // 17. Investment
    CategoryItemDef(
      id: 'cat_invest',
      nameFa: 'سود و سرمایه‌گذاری',
      nameEn: 'Investment Returns',
      icon: Icons.trending_up_rounded,
      color: Color(0xFF10B981),
      isExpense: false,
    ),

    // 18. Gift Received
    CategoryItemDef(
      id: 'cat_gift_in',
      nameFa: 'هدیه دریافتی',
      nameEn: 'Gifts Received',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFFEC4899),
      isExpense: false,
    ),

    // 19. Refund
    CategoryItemDef(
      id: 'cat_refund',
      nameFa: 'بازپرداخت و عودت',
      nameEn: 'Refund',
      icon: Icons.receipt_rounded,
      color: Color(0xFFE0B94A),
      isExpense: false,
    ),

    // 20. Sales
    CategoryItemDef(
      id: 'cat_sale',
      nameFa: 'فروش کالا',
      nameEn: 'Sales & Trade',
      icon: Icons.sell_rounded,
      color: Color(0xFF7C69EF),
      isExpense: false,
    ),

    // 21. Other Income
    CategoryItemDef(
      id: 'cat_other_inc',
      nameFa: 'سایر درآمدها',
      nameEn: 'Other Income',
      icon: Icons.add_circle_outline_rounded,
      color: Color(0xFF64748B),
      isExpense: false,
    ),
  ];

  static String getLocalizedCategoryName(String rawNameOrId, String lang) {
    if (lang == 'fa') return rawNameOrId;
    final all = [...expenseCategories, ...incomeCategories];
    for (final item in all) {
      if (item.nameFa == rawNameOrId || item.id == rawNameOrId) {
        return item.nameEn;
      }
    }
    return rawNameOrId;
  }
}
