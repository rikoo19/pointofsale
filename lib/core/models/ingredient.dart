class Ingredient {
  final String id;
  final String userId;
  final String name;
  final double stock;
  final double minStock;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Ingredient({
    required this.id,
    required this.userId,
    required this.name,
    required this.stock,
    this.minStock = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      stock: json['stock'].toDouble(),
      minStock: json['min_stock']?.toDouble() ?? 0,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'stock': stock,
      'min_stock': minStock,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Ingredient copyWith({
    String? id,
    String? userId,
    String? name,
    double? stock,
    double? minStock,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Ingredient(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isLowStock => stock <= minStock;
}
