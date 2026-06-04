import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';
import 'package:sqflite/sqflite.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Product> get activeProducts => 
      _products.where((product) => product.isActive).toList();

  List<Product> get lowStockProducts => [];

  Future<void> loadProducts({String? userId}) async {
    _setLoading(true);
    _clearError();

    try {
      if (userId == null) {
        throw Exception('User ID is required to load products');
      }
      
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      
      try {
        final cloud = await FirestoreService().getProducts(userId);
        if (cloud.isNotEmpty) {
          for (final p in cloud) {
            final upsert = {
              ...p,
              'user_id': userId,
              'created_at': (p['created_at'] ?? DateTime.now().toIso8601String()),
              'updated_at': (p['updated_at'] ?? DateTime.now().toIso8601String()),
            };
            await db.insert('products', upsert, conflictAlgorithm: ConflictAlgorithm.replace);
          }
        }
      } catch (_) {}
      
      final result = await db.query(
        'products',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'name ASC',
      );
      
      _products = result.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      final db = await DatabaseService.instance.getDatabaseForUser(product.userId);
      await db.insert('products', product.toJson());
      await FirestoreService().saveProduct(product.userId, product.toJson());
      
      _products.add(product);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      final db = await DatabaseService.instance.getDatabaseForUser(product.userId);
      await db.update(
        'products',
        product.copyWith(updatedAt: DateTime.now()).toJson(),
        where: 'id = ? AND user_id = ?',
        whereArgs: [product.id, product.userId],
      );
      await FirestoreService().saveProduct(product.userId, product.toJson());
      
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = product.copyWith(updatedAt: DateTime.now());
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId, {String? userId}) async {
    try {
      if (userId == null) {
        throw Exception('User ID is required to delete product');
      }
      
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      await db.update(
        'products',
        {'is_active': 0, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ? AND user_id = ?',
        whereArgs: [productId, userId],
      );
      await FirestoreService().deleteProduct(userId, productId);
      
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(
          isActive: false,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateStock(String productId, int newStock) async {}

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  Product? getProductByBarcode(String barcode) {
    try {
      return _products.firstWhere(
        (product) => product.barcode == barcode && product.isActive,
      );
    } catch (e) {
      return null;
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return activeProducts;
    
    final lowercaseQuery = query.toLowerCase();
    return activeProducts.where((product) =>
      product.name.toLowerCase().contains(lowercaseQuery) ||
      (product.description?.toLowerCase().contains(lowercaseQuery) ?? false) ||
      (product.sku?.toLowerCase().contains(lowercaseQuery) ?? false)
    ).toList();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
