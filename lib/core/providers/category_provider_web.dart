import 'package:flutter/foundation.dart' hide Category;
import '../models/category.dart';
import '../services/api_category_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Category> get activeCategories => 
      _categories.where((category) => category.isActive).toList();

  Future<void> _ensureToken() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> loadCategories({String? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiCategoryService(_token ?? '');
      _categories = await api.getCategories(userId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(Category category) async {
    try {
      await _ensureToken();
      final api = ApiCategoryService(_token ?? '');
      await api.saveCategory(category);
      _categories.add(category);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _ensureToken();
      final api = ApiCategoryService(_token ?? '');
      await api.updateCategory(category);
      final i = _categories.indexWhere((c) => c.id == category.id);
      if (i != -1) {
        _categories[i] = category;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String categoryId, {String? userId}) async {
    try {
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiCategoryService(_token ?? '');
      await api.deleteCategory(userId, categoryId);
      _categories.removeWhere((c) => c.id == categoryId);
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
}
