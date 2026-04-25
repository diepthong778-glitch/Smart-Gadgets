import '../core/utils/date_utils.dart';
import '../models/category_stat.dart';
import '../models/daily_stat.dart';
import '../models/expense_summary.dart';
import '../services/stats_api.dart';

class StatsRepository {
  final StatsApi _api;

  StatsRepository(this._api);

  Future<ExpenseSummary> summary(DateTime month) {
    return _api.summary(month);
  }

  Future<List<CategoryStat>> categories(DateTime month) {
    return _api.categories(month);
  }

  Future<List<DailyStat>> last7Days() {
    final today = AppDateUtils.startOfDay(DateTime.now());
    return _api.daily(
      start: today.subtract(const Duration(days: 6)),
      end: today.add(const Duration(days: 1)),
    );
  }
}
