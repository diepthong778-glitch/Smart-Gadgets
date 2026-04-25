import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'repositories/auth_repository.dart';
import 'repositories/budget_repository.dart';
import 'repositories/expense_repository.dart';
import 'repositories/stats_repository.dart';
import 'repositories/user_repository.dart';
import 'services/auth_api.dart';
import 'services/budget_api.dart';
import 'services/expense_api.dart';
import 'services/stats_api.dart';
import 'services/user_api.dart';

class AppDependencies {
  AppDependencies._() {
    tokenStorage = TokenStorage();
    apiClient = ApiClient(tokenStorage: tokenStorage);

    authApi = AuthApi(apiClient);
    expenseApi = ExpenseApi(apiClient);
    budgetApi = BudgetApi(apiClient);
    statsApi = StatsApi(apiClient);
    userApi = UserApi(apiClient);

    authRepository = AuthRepository(
      api: authApi,
      tokenStorage: tokenStorage,
    );
    expenseRepository = ExpenseRepository(expenseApi);
    budgetRepository = BudgetRepository(budgetApi);
    statsRepository = StatsRepository(statsApi);
    userRepository = UserRepository(
      userApi: userApi,
      expenseApi: expenseApi,
      budgetRepository: budgetRepository,
    );
  }

  static final AppDependencies instance = AppDependencies._();

  late final TokenStorage tokenStorage;
  late final ApiClient apiClient;

  late final AuthApi authApi;
  late final ExpenseApi expenseApi;
  late final BudgetApi budgetApi;
  late final StatsApi statsApi;
  late final UserApi userApi;

  late final AuthRepository authRepository;
  late final ExpenseRepository expenseRepository;
  late final BudgetRepository budgetRepository;
  late final StatsRepository statsRepository;
  late final UserRepository userRepository;
}
