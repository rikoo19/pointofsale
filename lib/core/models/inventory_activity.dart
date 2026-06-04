class InventoryActivity {
  final String id;
  final String userId;
  final String ingredientId;
  final String ingredientName;
  final String activityType; // 'add', 'add_stock', 'reduce_stock', 'delete'
  final double quantityBefore;
  final double quantityAfter;
  final double quantityChanged;
  final DateTime createdAt;
  final String? notes;
  final String? reason;
  final String? responsiblePerson;

  InventoryActivity({
    required this.id,
    required this.userId,
    required this.ingredientId,
    required this.ingredientName,
    required this.activityType,
    required this.quantityBefore,
    required this.quantityAfter,
    required this.quantityChanged,
    required this.createdAt,
    this.notes,
    this.reason,
    this.responsiblePerson,
  });

  factory InventoryActivity.fromJson(Map<String, dynamic> json) {
    return InventoryActivity(
      id: json['id'],
      userId: json['user_id'] ?? json['userId'] ?? 'unknown',
      ingredientId: json['ingredient_id'],
      ingredientName: json['ingredient_name'],
      activityType: json['activity_type'],
      quantityBefore: json['quantity_before'].toDouble(),
      quantityAfter: json['quantity_after'].toDouble(),
      quantityChanged: json['quantity_changed'].toDouble(),
      createdAt: DateTime.parse(json['created_at']),
      notes: json['notes'],
      reason: json['reason'],
      responsiblePerson: json['responsible_person'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ingredient_id': ingredientId,
      'ingredient_name': ingredientName,
      'activity_type': activityType,
      'quantity_before': quantityBefore,
      'quantity_after': quantityAfter,
      'quantity_changed': quantityChanged,
      'created_at': createdAt.toIso8601String(),
      'notes': notes,
      'reason': reason,
      'responsible_person': responsiblePerson,
    };
  }

  String get activityLabel {
    switch (activityType) {
      case 'add':
        return 'Tambah Bahan Baru';
      case 'add_stock':
        return 'Tambah Stok';
      case 'reduce_stock':
        return 'Kurangi Stok';
      case 'delete':
        return 'Hapus Bahan';
      default:
        return activityType;
    }
  }

  String get changeDescription {
    if (activityType == 'add') {
      return 'Stok awal: ${quantityAfter.toStringAsFixed(0)}';
    } else if (activityType == 'delete') {
      return 'Stok terakhir: ${quantityBefore.toStringAsFixed(0)}';
    } else {
      final sign = quantityChanged >= 0 ? '+' : '';
      return '${quantityBefore.toStringAsFixed(0)} → ${quantityAfter.toStringAsFixed(0)} ($sign${quantityChanged.toStringAsFixed(0)})';
    }
  }
}
