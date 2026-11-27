class PersonModel {
  final String id;
  final String name;
  final String? phoneNumber;
  /// Positive value: they owe me (طلبکارم / بدهکار به من)
  /// Negative value: I owe them (بدهکارم / بستانکار)
  final double debtBalance;
  final int avatarColorValue;
  final String? notes;

  const PersonModel({
    required this.id,
    required this.name,
    this.phoneNumber,
    this.debtBalance = 0.0,
    required this.avatarColorValue,
    this.notes,
    this.bookId = 'book_default',
  });

  final String bookId;

  bool get owesMe => debtBalance > 0.001;
  bool get iOweThem => debtBalance < -0.001;
  bool get isSettled => debtBalance.abs() <= 0.001;

  PersonModel copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    double? debtBalance,
    int? avatarColorValue,
    String? notes,
    String? bookId,
  }) {
    return PersonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      debtBalance: debtBalance ?? this.debtBalance,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      notes: notes ?? this.notes,
      bookId: bookId ?? this.bookId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'debtBalance': debtBalance,
      'avatarColorValue': avatarColorValue,
      'notes': notes,
      'bookId': bookId,
    };
  }

  factory PersonModel.fromJson(Map<String, dynamic> json) {
    return PersonModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      debtBalance: (json['debtBalance'] as num?)?.toDouble() ?? 0.0,
      avatarColorValue: json['avatarColorValue'] as int? ?? 0xFF7C69EF,
      notes: json['notes'] as String?,
      bookId: json['bookId'] as String? ?? 'book_default',
    );
  }
}
