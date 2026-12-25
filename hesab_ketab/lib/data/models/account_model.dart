enum AccountType {
  bankCard,
  cash,
  wallet,
  gold,
  crypto,
  savings,
}

class AccountModel {
  final String id;
  final String name;
  final AccountType type;
  final double balance;
  final String currency;
  final int colorValue;
  final String? bankName;
  final String? cardNumber;
  final String? accountNumber;
  final String? iban;
  final bool includeInTotal;
  final String bookId;

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.currency = 'IRT',
    required this.colorValue,
    this.bankName,
    this.cardNumber,
    this.accountNumber,
    this.iban,
    this.includeInTotal = true,
    this.bookId = 'book_default',
  });

  AccountModel copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? balance,
    String? currency,
    int? colorValue,
    String? bankName,
    String? cardNumber,
    String? accountNumber,
    String? iban,
    bool? includeInTotal,
    String? bookId,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      colorValue: colorValue ?? this.colorValue,
      bankName: bankName ?? this.bankName,
      cardNumber: cardNumber ?? this.cardNumber,
      accountNumber: accountNumber ?? this.accountNumber,
      iban: iban ?? this.iban,
      includeInTotal: includeInTotal ?? this.includeInTotal,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'balance': balance,
      'currency': currency,
      'colorValue': colorValue,
      'bankName': bankName,
      'cardNumber': cardNumber,
      'accountNumber': accountNumber,
      'iban': iban,
      'includeInTotal': includeInTotal,
      'bookId': bookId,
    };
  }

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: AccountType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AccountType.bankCard,
      ),
      balance: (json['balance'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'IRT',
      colorValue: json['colorValue'] as int? ?? 0xFF3FBC99,
      bankName: json['bankName'] as String?,
      cardNumber: json['cardNumber'] as String?,
      accountNumber: json['accountNumber'] as String?,
      iban: json['iban'] as String?,
      includeInTotal: json['includeInTotal'] as bool? ?? true,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}
