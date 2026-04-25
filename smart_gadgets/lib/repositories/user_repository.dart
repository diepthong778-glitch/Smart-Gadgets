import '../models/expense.dart';
import '../models/monthly_budget.dart';
import '../models/user.dart';
import '../services/expense_api.dart';
import '../services/user_api.dart';
import 'budget_repository.dart';

class ProfileOverview {
  final User user;
  final int totalSpent;
  final int expenseCount;
  final String topCategory;
  final MonthlyBudget currentBudget;

  const ProfileOverview({
    required this.user,
    required this.totalSpent,
    required this.expenseCount,
    required this.topCategory,
    required this.currentBudget,
  });
}

class UserRepository {
  final UserApi _userApi;
  final ExpenseApi _expenseApi;
  final BudgetRepository _budgetRepository;

  UserRepository({
    required UserApi userApi,
    required ExpenseApi expenseApi,
    required BudgetRepository budgetRepository,
  })  : _userApi = userApi,
        _expenseApi = expenseApi,
        _budgetRepository = budgetRepository;

  Future<User> me() {
    return _userApi.me();
  }

  Future<ProfileOverview> overview() async {
    final user = await _userApi.me();
    final expenses = await _expenseApi.list();
    final currentBudget = await _budgetRepository.getMonth(DateTime.now());

    final totalSpent = expenses.fold<int>(
      0,
      (sum, expense) => sum + expense.amount,
    );
    final topCategory = _topCategory(expenses);

    return ProfileOverview(
      user: user,
      totalSpent: totalSpent,
      expenseCount: expenses.length,
      topCategory: topCategory,
      currentBudget: currentBudget,
    );
  }

  String _topCategory(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return 'Chưa có dữ liệu';
    }

    final totals = <String, int>{};
    for (final expense in expenses) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }

    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.first.key;
  }
}
