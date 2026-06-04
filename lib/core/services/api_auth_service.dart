import 'api_client.dart';

class ApiAuthService {
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final client = ApiClient();
    final res = await client.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
    });
    return Map<String, dynamic>.from(res);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final client = ApiClient();
    final res = await client.post('/auth/login', {
      'email': email,
      'password': password,
    });
    return Map<String, dynamic>.from(res);
  }
}
