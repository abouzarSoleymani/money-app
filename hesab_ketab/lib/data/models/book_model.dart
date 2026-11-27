class BookModel {
  final String id;
  final String name;
  final String currency;
  final bool isDefault;
  final DateTime createdAt;

  const BookModel({
    required this.id,
    required this.name,
    this.currency = 'IRT',
    this.isDefault = false,
    required this.createdAt,
  });

  BookModel copyWith({
    String? id,
    String? name,
    String? currency,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return BookModel(
      id: id ?? this.id,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'currency': currency,
      'isDefault': isDefault,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as String,
      name: json['name'] as String,
      currency: json['currency'] as String? ?? 'IRT',
      isDefault: json['isDefault'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
