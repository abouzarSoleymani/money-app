class CategoryModel {
  final String id;
  final String name;
  final int iconCodePoint;
  final int colorValue;
  final bool isExpense;
  final double? budgetLimit;
  final String? parentId;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
    required this.isExpense,
    this.budgetLimit,
    this.parentId,
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    int? iconCodePoint,
    int? colorValue,
    bool? isExpense,
    double? budgetLimit,
    String? parentId,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      isExpense: isExpense ?? this.isExpense,
      budgetLimit: budgetLimit ?? this.budgetLimit,
      parentId: parentId ?? this.parentId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconCodePoint': iconCodePoint,
      'colorValue': colorValue,
      'isExpense': isExpense,
      'budgetLimit': budgetLimit,
      'parentId': parentId,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      iconCodePoint: json['iconCodePoint'] as int? ?? 0xe59c,
      colorValue: json['colorValue'] as int? ?? 0xFFFF7B51,
      isExpense: json['isExpense'] as bool? ?? true,
      budgetLimit: (json['budgetLimit'] as num?)?.toDouble(),
      parentId: json['parentId'] as String?,
    );
  }
}
