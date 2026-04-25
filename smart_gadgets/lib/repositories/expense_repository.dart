import '../models/expense.dart';
import '../services/expense_api.dart';

class ExpenseRepository {
  final ExpenseApi _api;

  ExpenseRepository(this._api);

  Future<List<Expense>> list({
    String? query,
    String? category,
  }) {
    return _api.list(query: query, category: category);
  }

  Future<Expense> getById(String id) {
    return _api.getById(id);
  }

  Future<List<Expense>> byDay(DateTime date) {
    return _api.byDay(date);
  }

  Future<List<Expense>> byMonth(DateTime month) {
    return _api.byMonth(month);
  }

  Future<Expense> create(ExpenseInput input) {
    return _api.create(input);
  }

  Future<Expense> update(String id, ExpenseInput input) {
    return _api.update(id, input);
  }

  Future<void> delete(String id) {
    return _api.delete(id);
  }
}
