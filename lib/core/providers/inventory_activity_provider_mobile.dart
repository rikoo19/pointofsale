import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../models/inventory_activity.dart';
import '../services/database_service.dart';

class InventoryActivityProvider with ChangeNotifier {
  List<InventoryActivity> _activities = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<InventoryActivity> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<InventoryActivity> getActivitiesByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return _activities.where((activity) => activity.createdAt.isAfter(startOfDay) && activity.createdAt.isBefore(endOfDay)).toList();
  }

  List<InventoryActivity> getActivitiesByIngredient(String ingredientId) {
    return _activities.where((activity) => activity.ingredientId == ingredientId).toList();
  }

  List<InventoryActivity> get todayActivities => getActivitiesByDate(DateTime.now());

  Future<void> loadActivities({String? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (userId == null) throw Exception('User ID is required to load activities');
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      final List<Map<String, dynamic>> maps = await db.query(
        'inventory_activities',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      _activities = maps.map((map) => InventoryActivity.fromJson(map)).toList();
    } catch (e) {
      _errorMessage = 'Gagal memuat aktivitas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addActivity(InventoryActivity activity, {String? userId}) async {
    try {
      if (userId == null) throw Exception('User ID is required to add activity');
      final db = await DatabaseService.instance.getDatabaseForUser(userId);
      await db.insert('inventory_activities', activity.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
      _activities.insert(0, activity);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal menambahkan log aktivitas: $e';
      rethrow;
    }
  }

  Map<String, List<InventoryActivity>> get activitiesGroupedByDate {
    final Map<String, List<InventoryActivity>> grouped = {};
    for (final activity in _activities) {
      final dateKey = '${activity.createdAt.year}-${activity.createdAt.month.toString().padLeft(2, '0')}-${activity.createdAt.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(activity);
    }
    return grouped;
  }
}
