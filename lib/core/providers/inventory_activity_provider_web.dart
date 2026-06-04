import 'package:flutter/foundation.dart';
import '../models/inventory_activity.dart';
import '../services/api_activity_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InventoryActivityProvider with ChangeNotifier {
  List<InventoryActivity> _activities = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  List<InventoryActivity> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _ensureToken() async {
    if (_token != null) return;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  List<InventoryActivity> getActivitiesByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return _activities.where((a) => a.createdAt.isAfter(startOfDay) && a.createdAt.isBefore(endOfDay)).toList();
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
      if (userId == null) throw Exception('User ID is required');
      await _ensureToken();
      final api = ApiActivityService(_token ?? '');
      _activities = await api.getActivities(userId);
    } catch (e) {
      _errorMessage = 'Gagal memuat aktivitas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addActivity(InventoryActivity activity, {String? userId}) async {
    try {
      await _ensureToken();
      final api = ApiActivityService(_token ?? '');
      await api.addActivity(activity);
      _activities.insert(0, activity);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal menambahkan log aktivitas: $e';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logAddIngredient({
    required String userId,
    required String ingredientId,
    required String ingredientName,
    required double initialStock,
    String? responsiblePerson,
  }) async {
    final activity = InventoryActivity(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      ingredientId: ingredientId,
      ingredientName: ingredientName,
      activityType: 'add',
      quantityBefore: 0,
      quantityAfter: initialStock,
      quantityChanged: initialStock,
      createdAt: DateTime.now(),
      responsiblePerson: responsiblePerson,
    );
    await addActivity(activity, userId: userId);
  }

  Future<void> logAddStock({
    required String userId,
    required String ingredientId,
    required String ingredientName,
    required double stockBefore,
    required double stockAfter,
    String? reason,
    String? responsiblePerson,
  }) async {
    final activity = InventoryActivity(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      ingredientId: ingredientId,
      ingredientName: ingredientName,
      activityType: 'add_stock',
      quantityBefore: stockBefore,
      quantityAfter: stockAfter,
      quantityChanged: stockAfter - stockBefore,
      createdAt: DateTime.now(),
      reason: reason,
      responsiblePerson: responsiblePerson,
    );
    await addActivity(activity, userId: userId);
  }

  Future<void> logReduceStock({
    required String userId,
    required String ingredientId,
    required String ingredientName,
    required double stockBefore,
    required double stockAfter,
    String? reason,
    String? responsiblePerson,
  }) async {
    final activity = InventoryActivity(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      ingredientId: ingredientId,
      ingredientName: ingredientName,
      activityType: 'reduce_stock',
      quantityBefore: stockBefore,
      quantityAfter: stockAfter,
      quantityChanged: stockAfter - stockBefore,
      createdAt: DateTime.now(),
      reason: reason,
      responsiblePerson: responsiblePerson,
    );
    await addActivity(activity, userId: userId);
  }

  Future<void> logDeleteIngredient({
    required String userId,
    required String ingredientId,
    required String ingredientName,
    required double lastStock,
    String? reason,
    String? responsiblePerson,
  }) async {
    final activity = InventoryActivity(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      ingredientId: ingredientId,
      ingredientName: ingredientName,
      activityType: 'delete',
      quantityBefore: lastStock,
      quantityAfter: 0,
      quantityChanged: -lastStock,
      createdAt: DateTime.now(),
      reason: reason,
      responsiblePerson: responsiblePerson,
    );
    await addActivity(activity, userId: userId);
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
