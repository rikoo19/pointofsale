import 'api_client.dart';

class ApiSettingsService {
  final String? token;
  ApiSettingsService({this.token});

  Future<Map<String, dynamic>> getSettings() async {
    final client = ApiClient(token: token);
    final res = await client.get('/settings');
    return Map<String, dynamic>.from(res as Map);
    
  }

  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> settings) async {
    final client = ApiClient(token: token);
    final res = await client.put('/settings', settings);
    return Map<String, dynamic>.from(res as Map);
  }
}
