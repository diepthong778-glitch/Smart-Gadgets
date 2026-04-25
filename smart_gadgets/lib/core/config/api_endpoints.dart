class ApiEndpoints {
  static const register = '/api/auth/register';
  static const login = '/api/auth/login';
  static const logout = '/api/auth/logout';
  static const authMe = '/api/auth/me';

  static const expenses = '/api/expenses';

  static String expense(String id) => '/api/expenses/$id';

  static const expensesDay = '/api/expenses/day';
  static const expensesMonth = '/api/expenses/month';

  static const budgetMonth = '/api/budgets/month';

  static const statsSummary = '/api/stats/summary';
  static const statsCategories = '/api/stats/categories';
  static const statsDaily = '/api/stats/daily';

  static const userMe = '/api/users/me';
}
