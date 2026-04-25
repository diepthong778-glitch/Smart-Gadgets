import '../core/config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/monthly_budget.dart';

class BudgetApi {
  final ApiClient _client;

  BudgetApi(this._client);

  Future<MonthlyBudget> getMonth(DateTime month) async {
    final data = await _client.get(
      ApiEndpoints.budgetMonth,
      queryParameters: {
        'year': month.year,
        'month': month.month,
      },
    );

    if (data is Map) {
      return MonthlyBudget.fromJson(data.cast<String, dynamic>());
    }

    return MonthlyBudget.empty(month);
  }

  Future<MonthlyBudget> updateMonth({
    required DateTime month,
    required int amount,
  }) async {
    final data = await _client.put(
      ApiEndpoints.budgetMonth,
      data: {
        'year': month.year,
        'month': month.month,
        'amount': amount,
      },
    );

    return MonthlyBudget.fromJson((data as Map).cast<String, dynamic>());
  }
}
