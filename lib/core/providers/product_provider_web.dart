import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_product_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Product> get activeProducts => _products.where((p) => p.isActive).toList();
  List<Product> get lowStockProducts => [];

  Future<void> _ensureToken() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> loadProducts({String? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiProductService(_token ?? '');
      _products = await api.getProducts(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      await _ensureToken();
      final api = ApiProductService(_token ?? '');
      await api.saveProduct(product);
      _products.add(product);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _ensureToken();
      final api = ApiProductService(_token ?? '');
      await api.updateProduct(product);
      final i = _products.indexWhere((p) => p.id == product.id);
      if (i != -1) {
        _products[i] = product;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId, {String? userId}) async {
    try {
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiProductService(_token ?? '');
      await api.deleteProduct(userId, productId);
      _products.removeWhere((p) => p.id == productId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Product? getProductByBarcode(String barcode) {
    try {
      return _products.firstWhere((p) => p.barcode == barcode && p.isActive);
    } catch (_) {
      return null;
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return activeProducts;
    final q = query.toLowerCase();
    return activeProducts.where((p) =>
      p.name.toLowerCase().contains(q) ||
      (p.description?.toLowerCase().contains(q) ?? false) ||
      (p.sku?.toLowerCase().contains(q) ?? false)
    ).toList();
  }
}
