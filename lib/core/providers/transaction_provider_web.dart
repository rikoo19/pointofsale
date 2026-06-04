import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../models/product.dart';
import 'product_provider.dart';
import 'settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  final List<TransactionItem> _currentCart = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _discountAmount = 0.0;
  double _discountPercentage = 0.0;
  SettingsProvider? _settingsProvider;
  String? _pendingTransactionId;
  String? _token;

  List<Transaction> get transactions => _transactions;
  List<TransactionItem> get currentCart => _currentCart;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get taxRate => _settingsProvider?.taxRate ?? 0.1;
  double get discountAmount => _discountAmount;
  double get discountPercentage => _discountPercentage;

  Future<void> _ensureToken() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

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
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiTransactionService(_token ?? '');
      final list = await api.getTransactions(userId);
      _transactions = list.map((json) => Transaction.fromJson({...json, 'items': []})).toList();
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
      await _ensureToken();
      final api = ApiTransactionService(_token ?? '');
      final transaction = Transaction(
        id: 'txn-${DateTime.now().millisecondsSinceEpoch}',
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
      await api.saveTransaction(transaction);
      _transactions.insert(0, transaction);
      clearCart();
      return transaction.id;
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
      await _ensureToken();
      final api = ApiTransactionService(_token ?? '');
      final transaction = Transaction(
        id: 'txn-${DateTime.now().millisecondsSinceEpoch}',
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
      await api.saveTransaction(transaction);
      _transactions.insert(0, transaction);
      clearCart();
      return transaction.id;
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
      await _ensureToken();
      final api = ApiTransactionService(_token ?? '');
      await api.deleteTransaction(userId, transactionId);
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
