import 'api_client.dart';
import '../models/category.dart';

class ApiCategoryService {
  final String token;
  ApiCategoryService(this.token);

  Future<List<Category>> getCategories(String userId) async {
    final client = ApiClient(token: token);
    final res = await client.get('/users/$userId/categories');
    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map((e) => Category.fromJson(e)).toList();
  }

  Future<bool> saveCategory(Category category) async {
    final client = ApiClient(token: token);
    await client.post('/users/${category.userId}/categories', category.toJson());
    return true;
  }

  Future<bool> updateCategory(Category category) async {
    final client = ApiClient(token: token);
    await client.patch('/users/${category.userId}/categories/${category.id}', category.toJson());
    return true;
  }

  Future<bool> deleteCategory(String userId, String categoryId) async {
    final client = ApiClient(token: token);
    await client.delete('/users/$userId/categories/$categoryId');
    return true;
  }
}
