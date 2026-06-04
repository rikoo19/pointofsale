import 'api_client.dart';
import '../models/transaction.dart' as tmodel;

class ApiTransactionService {
  final String token;
  ApiTransactionService(this.token);

  Future<List<Map<String, dynamic>>> getTransactions(String userId) async {
    final client = ApiClient(token: token);
    final res = await client.get('/users/$userId/transactions');
    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<bool> saveTransaction(tmodel.Transaction transaction) async {
    final client = ApiClient(token: token);
    await client.post('/users/${transaction.userId}/transactions', transaction.toJson());
    return true;
  }

  Future<bool> deleteTransaction(String userId, String transactionId) async {
    final client = ApiClient(token: token);
    await client.delete('/users/$userId/transactions/$transactionId');
    return true;
  }
}
