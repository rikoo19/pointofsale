import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../models/product.dart';
import '../services/database_service.dart';
import 'product_provider.dart';
import 'settings_provider.dart';

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  final List<TransactionItem> _currentCart = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _discountAmount = 0.0;
  double _discountPercentage = 0.0;
  SettingsProvider? _settingsProvider;
  String? _pendingTransactionId;

  List<Transaction> get transactions => _transactions;
  List<TransactionItem> get currentCart => _currentCart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get taxRate => _settingsProvider?.taxRate ?? 0.1;
  double get discountAmount => _discountAmount;
  double get discountPercentage => _discountPercentage;

  double get cartSubtotal => _currentCart.fold(0.0, (sum, item) => sum + item.total);
  double get cartTax => cartSubtotal * taxRate;
  double get cartTotal => cartSubtotal + cartTax - _discountAmount;
  double get subtotal => cartSubtotal;
  double get tax => cartTax;
  double get total => cartTotal;

  int get cartItemCount => _currentCart.fold(0, (sum, item) => sum + item.quantity);

  void setSettingsProvider(SettingsProvider settingsProvider) {
    _settingsProvider = settingsProvider;
    notifyListeners();
  }

  Future<void> loadTransactions({String? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (userId == null) throw Exception('User ID is required to load transactions');
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      final result = await db.query(
        'transactions',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      List<Transaction> loaded = [];
      for (final transactionData in result) {
        final itemsResult = await db.query(
          'transaction_items',
          where: 'transaction_id = ?',
          whereArgs: [transactionData['id']],
        );
        final items = itemsResult.map((item) => TransactionItem.fromJson(item)).toList();
        loaded.add(Transaction.fromJson({
          ...transactionData,
          'items': items.map((e) => e.toJson()).toList(),
        }));
      }
      _transactions = loaded;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addToCart(Product product, {int quantity = 1}) {
    final idx = _currentCart.indexWhere((item) => item.productId == product.id);
    if (idx != -1) {
      final existing = _currentCart[idx];
      final newQty = existing.quantity + quantity;
      _currentCart[idx] = TransactionItem(
        productId: product.id,
        productName: product.name,
        price: product.price,
        quantity: newQty,
        total: product.price * newQty,
      );
    } else {
      _currentCart.add(TransactionItem(
        productId: product.id,
        productName: product.name,
        price: product.price,
        quantity: quantity,
        total: product.price * quantity,
      ));
    }
    notifyListeners();
  }

  void updateCartItemQuantity(String productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(productId);
      return;
    }
    final i = _currentCart.indexWhere((item) => item.productId == productId);
    if (i != -1) {
      final item = _currentCart[i];
      _currentCart[i] = TransactionItem(
        productId: item.productId,
        productName: item.productName,
        price: item.price,
        quantity: newQuantity,
        total: item.price * newQuantity,
      );
      notifyListeners();
    }
  }

  void removeFromCart(String productId) {
    _currentCart.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  void clearCart() {
    _currentCart.clear();
    _discountAmount = 0.0;
    _discountPercentage = 0.0;
    _pendingTransactionId = null;
    notifyListeners();
  }

  void setDiscount(double amount) {
    _discountAmount = amount;
    notifyListeners();
  }

  Future<String?> processTransaction({
    required String userId,
    required String paymentMethod,
    String? customerName,
    String? customerPhone,
    String? notes,
    required ProductProvider productProvider,
  }) async {
    if (_currentCart.isEmpty) {
      _errorMessage = 'Keranjang kosong';
      notifyListeners();
      return null;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      final transactionId = 'txn-${DateTime.now().millisecondsSinceEpoch}';
      final transaction = Transaction(
        id: transactionId,
        userId: userId,
        items: List.from(_currentCart),
        subtotal: cartSubtotal,
        tax: cartTax,
        discount: _discountAmount,
        total: cartTotal,
        paymentMethod: paymentMethod,
        status: 'completed',
        createdAt: DateTime.now(),
        customerName: customerName,
        customerPhone: customerPhone,
        notes: notes,
      );
      await db.insert('transactions', {
        'id': transaction.id,
        'user_id': transaction.userId,
        'subtotal': transaction.subtotal,
        'tax': transaction.tax,
        'discount': transaction.discount,
        'total': transaction.total,
        'payment_method': transaction.paymentMethod,
        'status': transaction.status,
        'created_at': transaction.createdAt.toIso8601String(),
        'customer_name': transaction.customerName,
        'customer_phone': transaction.customerPhone,
        'notes': transaction.notes,
      });
      for (final item in _currentCart) {
        await db.insert('transaction_items', {
          'transaction_id': transactionId,
          'product_id': item.productId,
          'product_name': item.productName,
          'price': item.price,
          'quantity': item.quantity,
          'total': item.total,
          'notes': item.notes,
        });
      }
      _transactions.insert(0, transaction);
      if (_pendingTransactionId != null) {
        try {
          await db.delete('transaction_items', where: 'transaction_id = ?', whereArgs: [_pendingTransactionId]);
          await db.delete('transactions', where: 'id = ?', whereArgs: [_pendingTransactionId]);
          _transactions.removeWhere((t) => t.id == _pendingTransactionId);
        } catch (_) {}
        _pendingTransactionId = null;
      }
      clearCart();
      return transactionId;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return _transactions.where((t) {
      final d = t.createdAt;
      return d.isAfter(start.subtract(const Duration(days: 1))) && d.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  double getTotalSalesByDateRange(DateTime start, DateTime end) {
    final txs = getTransactionsByDateRange(start, end);
    return txs.fold(0.0, (sum, t) => sum + t.total);
  }

  List<Transaction> get pendingTransactions => _transactions.where((t) => t.status == 'pending').toList();

  Future<String?> savePendingBill({
    required String userId,
    required String description,
    String? customerName,
    String? customerPhone,
    required ProductProvider productProvider,
  }) async {
    if (_currentCart.isEmpty) {
      _errorMessage = 'Keranjang kosong';
      notifyListeners();
      return null;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      final transactionId = 'txn-${DateTime.now().millisecondsSinceEpoch}';
      final transaction = Transaction(
        id: transactionId,
        userId: userId,
        items: List.from(_currentCart),
        subtotal: cartSubtotal,
        tax: cartTax,
        discount: _discountAmount,
        total: cartTotal,
        paymentMethod: 'pending',
        status: 'pending',
        createdAt: DateTime.now(),
        customerName: customerName,
        customerPhone: customerPhone,
        notes: description,
      );
      await db.insert('transactions', {
        'id': transaction.id,
        'user_id': transaction.userId,
        'subtotal': transaction.subtotal,
        'tax': transaction.tax,
        'discount': transaction.discount,
        'total': transaction.total,
        'payment_method': transaction.paymentMethod,
        'status': transaction.status,
        'created_at': transaction.createdAt.toIso8601String(),
        'customer_name': transaction.customerName,
        'customer_phone': transaction.customerPhone,
        'notes': transaction.notes,
      });
      for (final item in _currentCart) {
        await db.insert('transaction_items', {
          'transaction_id': transactionId,
          'product_id': item.productId,
          'product_name': item.productName,
          'price': item.price,
          'quantity': item.quantity,
          'total': item.total,
          'notes': item.notes,
        });
      }
      _transactions.insert(0, transaction);
      clearCart();
      return transactionId;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPendingBillToCart(Transaction transaction, ProductProvider productProvider) async {
    clearCart();
    _pendingTransactionId = transaction.id;
    if (transaction.discount > 0) {
      _discountAmount = transaction.discount;
      _discountPercentage = 0;
    }
    for (final item in transaction.items) {
      final product = productProvider.getProductById(item.productId);
      if (product != null) addToCart(product, quantity: item.quantity);
    }
    notifyListeners();
  }

  Future<void> deletePendingBill(String transactionId, {String? userId}) async {
    try {
      if (userId == null) throw Exception('User ID is required');
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      await db.delete('transaction_items', where: 'transaction_id = ?', whereArgs: [transactionId]);
      await db.delete('transactions', where: 'id = ? AND user_id = ?', whereArgs: [transactionId, userId]);
      _transactions.removeWhere((t) => t.id == transactionId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void applyDiscountAmount(double amount) {
    _discountAmount = amount;
    _discountPercentage = 0.0;
    notifyListeners();
  }

  void applyDiscountPercentage(double percentage) {
    _discountPercentage = percentage;
    _discountAmount = cartSubtotal * (percentage / 100);
    notifyListeners();
  }

  void clearDiscount() {
    _discountAmount = 0.0;
    _discountPercentage = 0.0;
    notifyListeners();
  }
}
