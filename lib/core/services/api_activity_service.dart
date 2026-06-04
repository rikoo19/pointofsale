import 'api_client.dart';
import '../models/inventory_activity.dart';

class ApiActivityService {
  final String token;
  ApiActivityService(this.token);

  Future<List<InventoryActivity>> getActivities(String userId) async {
    final client = ApiClient(token: token);
    final res = await client.get('/users/$userId/activities');
    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map((e) => InventoryActivity.fromJson(e)).toList();
  }

  Future<bool> addActivity(InventoryActivity activity) async {
    final client = ApiClient(token: token);
    await client.post('/users/${activity.userId}/activities', activity.toJson());
    return true;
  }
}
