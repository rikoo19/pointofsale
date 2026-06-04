import 'package:flutter/foundation.dart' hide Category;
import '../models/category.dart';
import '../services/database_service.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Category> get activeCategories => 
      _categories.where((category) => category.isActive).toList();

  Future<void> loadCategories({String? userId}) async {
    _setLoading(true);
    _clearError();

    try {
      if (userId == null) {
        throw Exception('User ID is required to load categories');
      }
      
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      
      final result = await db.query(
        'categories',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'name ASC',
      );
      
      _categories = result.map((json) => Category.fromJson(json)).toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addCategory(Category category) async {
    try {
      final db = await DatabaseService.instance.getDatabaseForUser(category.userId);
      await db.insert('categories', category.toJson());
      
      _categories.add(category);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      final db = await DatabaseService.instance.getDatabaseForUser(category.userId);
      await db.update(
        'categories',
        category.toJson(),
        where: 'id = ? AND user_id = ?',
        whereArgs: [category.id, category.userId],
      );
      
      final index = _categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        _categories[index] = category;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String categoryId, {String? userId}) async {
    try {
      if (userId == null) {
        throw Exception('User ID is required to delete category');
      }
      
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      await db.delete(
        'categories',
        where: 'id = ? AND user_id = ?',
        whereArgs: [categoryId, userId],
      );
      
      _categories.removeWhere((category) => category.id == categoryId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Category> searchCategories(String query) {
    if (query.isEmpty) return activeCategories;
    
    final lowercaseQuery = query.toLowerCase();
    return activeCategories.where((category) =>
      category.name.toLowerCase().contains(lowercaseQuery) ||
      category.description.toLowerCase().contains(lowercaseQuery)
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
