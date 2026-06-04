import 'api_client.dart';
import '../models/product.dart';

class ApiProductService {
  final String token;
  ApiProductService(this.token);

  Future<List<Product>> getProducts(String userId) async {
    final client = ApiClient(token: token);
    final res = await client.get('/users/$userId/products');
    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map((e) => Product.fromJson(e)).toList();
  }

  Future<bool> saveProduct(Product product) async {
    final client = ApiClient(token: token);
    final body = product.toJson();
    await client.post('/users/${product.userId}/products', body);
    return true;
  }

  Future<bool> updateProduct(Product product) async {
    final client = ApiClient(token: token);
    final body = product.toJson();
    await client.patch('/users/${product.userId}/products/${product.id}', body);
    return true;
  }

  Future<bool> deleteProduct(String userId, String productId) async {
    final client = ApiClient(token: token);
    await client.delete('/users/$userId/products/$productId');
    return true;
  }
}
