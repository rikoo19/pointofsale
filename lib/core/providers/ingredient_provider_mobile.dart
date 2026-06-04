import 'package:flutter/foundation.dart';
import '../models/ingredient.dart';
import '../services/database_service.dart';
import 'package:sqflite/sqflite.dart';

class IngredientProvider extends ChangeNotifier {
  List<Ingredient> _ingredients = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Ingredient> get ingredients => _ingredients;
  List<Ingredient> get activeIngredients => _ingredients.where((ing) => ing.isActive).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadIngredients({String? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (userId == null) {
        throw Exception('User ID is required to load ingredients');
      }
      
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      
      final result = await db.query(
        'ingredients',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'name ASC',
      );
      _ingredients = result.map((data) => Ingredient.fromJson(data)).toList();
    } catch (e) {
      _errorMessage = 'Gagal memuat bahan baku: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addIngredient(Ingredient ingredient) async {
    try {
      final db = await DatabaseService.instance.getDatabaseForUser(ingredient.userId);
      await db.insert('ingredients', ingredient.toJson());
      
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
      final db = await DatabaseService.instance.getDatabaseForUser(ingredient.userId);
      await db.update(
        'ingredients',
        ingredient.toJson(),
        where: 'id = ? AND user_id = ?',
        whereArgs: [ingredient.id, ingredient.userId],
      );
      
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
      if (userId == null) {
        throw Exception('User ID is required to delete ingredient');
      }
      
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      await db.delete(
        'ingredients',
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );
      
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
