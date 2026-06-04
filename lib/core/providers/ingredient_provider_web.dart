import 'package:flutter/foundation.dart';
import '../models/ingredient.dart';
import '../services/api_ingredient_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IngredientProvider extends ChangeNotifier {
  List<Ingredient> _ingredients = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  List<Ingredient> get ingredients => _ingredients;
  List<Ingredient> get activeIngredients => _ingredients.where((ing) => ing.isActive).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _ensureToken() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> loadIngredients({String? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiIngredientService(_token ?? '');
      _ingredients = await api.getIngredients(userId);
    } catch (e) {
      _errorMessage = 'Gagal memuat bahan baku: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addIngredient(Ingredient ingredient) async {
    try {
      await _ensureToken();
      final api = ApiIngredientService(_token ?? '');
      await api.saveIngredient(ingredient);
      _ingredients.add(ingredient);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal menambahkan bahan baku: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateIngredient(Ingredient ingredient) async {
    try {
      await _ensureToken();
      final api = ApiIngredientService(_token ?? '');
      await api.updateIngredient(ingredient);
      final index = _ingredients.indexWhere((p) => p.id == ingredient.id);
      if (index != -1) {
        _ingredients[index] = ingredient;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Gagal memperbarui bahan baku: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteIngredient(String id, {String? userId}) async {
    try {
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiIngredientService(_token ?? '');
      await api.deleteIngredient(userId, id);
      _ingredients.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal menghapus bahan baku: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateStock(String id, double newStock) async {
    try {
      final ingredient = _ingredients.firstWhere((ing) => ing.id == id);
      final updated = ingredient.copyWith(
        stock: newStock,
        updatedAt: DateTime.now(),
      );
      await updateIngredient(updated);
    } catch (e) {
      _errorMessage = 'Gagal memperbarui stok: $e';
      notifyListeners();
      rethrow;
    }
  }

  List<Ingredient> searchIngredients(String query) {
    final lowercaseQuery = query.toLowerCase();
    return activeIngredients.where((ingredient) =>
      ingredient.name.toLowerCase().contains(lowercaseQuery)
    ).toList();
  }

  List<Ingredient> get lowStockIngredients =>
      activeIngredients.where((ing) => ing.isLowStock).toList();
}
