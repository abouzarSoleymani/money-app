class CurrencyDef {
  final String code;
  final String nameFa;
  final String nameEn;
  final String symbolFa;
  final String symbolEn;
  final double rateToToman; // Base conversion rate

  const CurrencyDef({
    required this.code,
    required this.nameFa,
    required this.nameEn,
    required this.symbolFa,
    required this.symbolEn,
    required this.rateToToman,
  });

  String getName(String lang) => lang == 'en' ? nameEn : nameFa;
  String getSymbol(String lang) => lang == 'en' ? symbolEn : symbolFa;
}

class AppCurrencies {
  static const List<CurrencyDef> currencies = [
    CurrencyDef(code: 'IRT', nameFa: 'تومان ایران', nameEn: 'Iranian Toman', symbolFa: 'تومان', symbolEn: 'Toman', rateToToman: 1.0),
    CurrencyDef(code: 'IRR', nameFa: 'ریال ایران', nameEn: 'Iranian Rial', symbolFa: 'ریال', symbolEn: 'Rial', rateToToman: 0.1),
    CurrencyDef(code: 'USD', nameFa: 'دلار آمریکا', nameEn: 'US Dollar', symbolFa: '\$', symbolEn: '\$', rateToToman: 65000.0),
    CurrencyDef(code: 'EUR', nameFa: 'یورو اروپا', nameEn: 'Euro', symbolFa: '€', symbolEn: '€', rateToToman: 70000.0),
    CurrencyDef(code: 'GBP', nameFa: 'پوند انگلیس', nameEn: 'British Pound', symbolFa: '£', symbolEn: '£', rateToToman: 82000.0),
    CurrencyDef(code: 'AED', nameFa: 'درهم امارات', nameEn: 'UAE Dirham', symbolFa: 'د.إ', symbolEn: 'AED', rateToToman: 17700.0),
    CurrencyDef(code: 'TRY', nameFa: 'لیر ترکیه', nameEn: 'Turkish Lira', symbolFa: '₺', symbolEn: 'TRY', rateToToman: 2000.0),
    CurrencyDef(code: 'CAD', nameFa: 'دلار کانادا', nameEn: 'Canadian Dollar', symbolFa: 'C\$', symbolEn: 'C\$', rateToToman: 47500.0),
    CurrencyDef(code: 'AUD', nameFa: 'دلار استرالیا', nameEn: 'Australian Dollar', symbolFa: 'A\$', symbolEn: 'A\$', rateToToman: 42500.0),
    CurrencyDef(code: 'USDT', nameFa: 'تتر (USDT)', nameEn: 'Tether (USDT)', symbolFa: '₮', symbolEn: 'USDT', rateToToman: 65500.0),
    CurrencyDef(code: 'BTC', nameFa: 'بیت‌کوین (BTC)', nameEn: 'Bitcoin (BTC)', symbolFa: '₿', symbolEn: 'BTC', rateToToman: 4400000000.0),
    CurrencyDef(code: 'ETH', nameFa: 'اتریوم (ETH)', nameEn: 'Ethereum (ETH)', symbolFa: 'Ξ', symbolEn: 'ETH', rateToToman: 220000000.0),
  ];

  static CurrencyDef getByCode(String code) {
    return currencies.firstWhere(
      (c) => c.code.toUpperCase() == code.toUpperCase(),
      orElse: () => currencies[0],
    );
  }

  static String getCurrencySymbol(String code, String lang) {
    final cur = getByCode(code);
    return cur.getSymbol(lang);
  }
}
