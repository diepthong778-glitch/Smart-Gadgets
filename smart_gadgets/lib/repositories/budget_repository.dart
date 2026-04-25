import '../models/monthly_budget.dart';
import '../services/budget_api.dart';

class BudgetRepository {
  final BudgetApi _api;

  BudgetRepository(this._api);

  Future<MonthlyBudget> getMonth(DateTime month) {
    return _api.getMonth(month);
  }

  Future<MonthlyBudget> updateMonth({
    required DateTime month,
    required int amount,
  }) {
    return _api.updateMonth(month: month, amount: amount);
  }
}
