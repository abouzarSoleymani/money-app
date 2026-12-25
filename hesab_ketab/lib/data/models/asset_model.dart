enum AssetType {
  goldGram,
  gold24k,
  goldMesghal,
  goldCoinEmami,
  goldCoinBahar,
  goldCoinHalfQuarter,
  silver,
  copper,
  platinum,
  foreignCurrency,
  stocks,
  investmentFund,
  realEstate,
  vehicle,
  crypto,
  other,
}

class AssetModel {
  final String id;
  final String title;
  final AssetType type;
  final double quantity;
  final double unitBuyPrice;
  final double unitCurrentPrice;
  final String currency;
  final String? notes;
  final String bookId;

  const AssetModel({
    required this.id,
    required this.title,
    required this.type,
    required this.quantity,
    required this.unitBuyPrice,
    required this.unitCurrentPrice,
    this.currency = 'IRT',
    this.notes,
    this.bookId = 'book_default',
  });

  double get totalBuyValue => quantity * unitBuyPrice;
  double get totalCurrentValue => quantity * unitCurrentPrice;
  double get profitLoss => totalCurrentValue - totalBuyValue;
  double get profitLossPercent =>
      totalBuyValue > 0 ? ((profitLoss / totalBuyValue) * 100) : 0.0;

  String get typeNameFa {
    switch (type) {
      case AssetType.goldGram:
        return 'طلا (گرم ۱۸ عیار)';
      case AssetType.gold24k:
        return 'طلای ۲۴ عیار / شمش';
      case AssetType.goldMesghal:
        return 'طلا (مثقال)';
      case AssetType.goldCoinEmami:
        return 'سکه تمام امامی';
      case AssetType.goldCoinBahar:
        return 'سکه تمام بهار آزادی';
      case AssetType.goldCoinHalfQuarter:
        return 'نیم / ربع / گرمی سکه';
      case AssetType.silver:
        return 'نقره (گرم / شمش)';
      case AssetType.copper:
        return 'مس';
      case AssetType.platinum:
        return 'پلاتین';
      case AssetType.foreignCurrency:
        return 'ارز خارجی (دلار / یورو / ...)';
      case AssetType.stocks:
        return 'سهام و بورس';
      case AssetType.investmentFund:
        return 'صندوق سرمایه‌گذاری / سپرده';
      case AssetType.realEstate:
        return 'املاک و مستغلات';
      case AssetType.vehicle:
        return 'خودرو و وسایل نقلیه';
      case AssetType.crypto:
        return 'ارز دیجیتال / رمزارز';
      case AssetType.other:
        return 'سایر دارایی‌ها';
    }
  }

  String getTypeName(String lang) {
    if (lang == 'en') {
      switch (type) {
        case AssetType.goldGram:
          return 'Gold (18k Gram)';
        case AssetType.gold24k:
          return 'Gold (24k / Bullion)';
        case AssetType.goldMesghal:
          return 'Gold (Mesghal)';
        case AssetType.goldCoinEmami:
          return 'Emami Gold Coin';
        case AssetType.goldCoinBahar:
          return 'Bahar Azadi Gold Coin';
        case AssetType.goldCoinHalfQuarter:
          return 'Half / Quarter Gold Coin';
        case AssetType.silver:
          return 'Silver';
        case AssetType.copper:
          return 'Copper';
        case AssetType.platinum:
          return 'Platinum';
        case AssetType.foreignCurrency:
          return 'Foreign Currency (USD/EUR)';
        case AssetType.stocks:
          return 'Stocks & Equities';
        case AssetType.investmentFund:
          return 'Investment Fund / Deposit';
        case AssetType.realEstate:
          return 'Real Estate';
        case AssetType.vehicle:
          return 'Vehicles';
        case AssetType.crypto:
          return 'Cryptocurrency';
        case AssetType.other:
          return 'Other Assets';
      }
    }
    return typeNameFa;
  }

  AssetModel copyWith({
    String? id,
    String? title,
    AssetType? type,
    double? quantity,
    double? unitBuyPrice,
    double? unitCurrentPrice,
    String? currency,
    String? notes,
    String? bookId,
  }) {
    return AssetModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      unitBuyPrice: unitBuyPrice ?? this.unitBuyPrice,
      unitCurrentPrice: unitCurrentPrice ?? this.unitCurrentPrice,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'quantity': quantity,
      'unitBuyPrice': unitBuyPrice,
      'unitCurrentPrice': unitCurrentPrice,
      'currency': currency,
      'notes': notes,
      'bookId': bookId,
    };
  }

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'] as String,
      title: json['title'] as String,
      type: AssetType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AssetType.other,
      ),
      quantity: (json['quantity'] as num).toDouble(),
      unitBuyPrice: (json['unitBuyPrice'] as num).toDouble(),
      unitCurrentPrice: (json['unitCurrentPrice'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'IRT',
      notes: json['notes'] as String?,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}
