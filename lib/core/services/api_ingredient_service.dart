import 'api_client.dart';
import '../models/ingredient.dart';

class ApiIngredientService {
  final String token;
  ApiIngredientService(this.token);

  Future<List<Ingredient>> getIngredients(String userId) async {
    final client = ApiClient(token: token);
    final res = await client.get('/users/$userId/ingredients');
    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map((e) => Ingredient.fromJson(e)).toList();
  }

  Future<bool> saveIngredient(Ingredient ingredient) async {
    final client = ApiClient(token: token);
    await client.post('/users/${ingredient.userId}/ingredients', ingredient.toJson());
    return true;
  }

  Future<bool> updateIngredient(Ingredient ingredient) async {
    final client = ApiClient(token: token);
    await client.patch('/users/${ingredient.userId}/ingredients/${ingredient.id}', ingredient.toJson());
    return true;
  }

  Future<bool> deleteIngredient(String userId, String ingredientId) async {
    final client = ApiClient(token: token);
    await client.delete('/users/$userId/ingredients/$ingredientId');
    return true;
  }
}
