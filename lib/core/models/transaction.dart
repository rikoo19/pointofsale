class Transaction {
  final String id;
  final String userId;
  final List<TransactionItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final String paymentMethod; // 'cash', 'card', 'digital_wallet'
  final String status; // 'pending', 'completed', 'cancelled', 'refunded'
  final DateTime createdAt;
  final String? notes;
  final String? customerName;
  final String? customerPhone;

  Transaction({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    this.tax = 0.0,
    this.discount = 0.0,
    required this.total,
    required this.paymentMethod,
    this.status = 'pending',
    required this.createdAt,
    this.notes,
    this.customerName,
    this.customerPhone,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      userId: json['user_id'],
      items: (json['items'] as List)
          .map((item) => TransactionItem.fromJson(item))
          .toList(),
      subtotal: json['subtotal'].toDouble(),
      tax: json['tax']?.toDouble() ?? 0.0,
      discount: json['discount']?.toDouble() ?? 0.0,
      total: json['total'].toDouble(),
      paymentMethod: json['payment_method'],
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
      notes: json['notes'],
      customerName: json['customer_name'],
      customerPhone: json['customer_phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'total': total,
      'payment_method': paymentMethod,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'notes': notes,
      'customer_name': customerName,
      'customer_phone': customerPhone,
    };
  }
}

class TransactionItem {
  final String productId;
  final String productName;
  final double price;
  final int quantity;
  final double total;
  final String? notes;

  TransactionItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.total,
    this.notes,
  });
  
  // Alias for MOKA POS compatibility
  double get totalPrice => total;

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      productId: json['product_id'],
      productName: json['product_name'],
      price: json['price'].toDouble(),
      quantity: json['quantity'],
      total: json['total'].toDouble(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'quantity': quantity,
      'total': total,
      'notes': notes,
    };
  }
}
