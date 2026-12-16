import '../models/budget.dart';
import '../models/summary.dart';
import '../models/transaction.dart';
import 'api_client.dart';

class LedgerService {
  const LedgerService(this._apiClient);

  final ApiClient _apiClient;

  Future<List<TransactionModel>> fetchTransactions({
    String? month,
    String? category,
    String? type,
  }) async {
    final data = await _apiClient.get(
      '/transactions',
      queryParams: {
        'month': month,
        'category': category,
        'type': type,
      },
    );
    final list = data as List<dynamic>;
    return list
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<TransactionModel> createTransaction(
    Map<String, dynamic> payload,
  ) async {
    final data = await _apiClient.post('/transactions', body: payload);
    return TransactionModel.fromJson(data as Map<String, dynamic>);
  }

  Future<TransactionModel> updateTransaction(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final data = await _apiClient.patch('/transactions/$id', body: payload);
    return TransactionModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteTransaction(int id) async {
    await _apiClient.delete('/transactions/$id');
  }

  Future<SummaryModel> fetchSummary(String month) async {
    final data = await _apiClient.get(
      '/summary',
      queryParams: {'month': month},
    );
    return SummaryModel.fromJson(data as Map<String, dynamic>);
  }

  Future<BudgetModel> fetchBudget(String month) async {
    final data = await _apiClient.get(
      '/budget',
      queryParams: {'month': month},
    );
    return BudgetModel.fromJson(data as Map<String, dynamic>);
  }

  Future<BudgetModel> upsertBudget({
    required String month,
    required double limitAmount,
  }) async {
    final data = await _apiClient.put(
      '/budget',
      body: {
        'month': month,
        'limit_amount': limitAmount,
      },
    );
    return BudgetModel.fromJson(data as Map<String, dynamic>);
  }
}
