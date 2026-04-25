import '../core/config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/utils/date_utils.dart';
import '../models/category_stat.dart';
import '../models/daily_stat.dart';
import '../models/expense_summary.dart';

class StatsApi {
  final ApiClient _client;

  StatsApi(this._client);

  Future<ExpenseSummary> summary(DateTime month) async {
    final data = await _client.get(
      ApiEndpoints.statsSummary,
      queryParameters: {
        'year': month.year,
        'month': month.month,
      },
    );
    return ExpenseSummary.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<List<CategoryStat>> categories(DateTime month) async {
    final data = await _client.get(
      ApiEndpoints.statsCategories,
      queryParameters: {
        'year': month.year,
        'month': month.month,
      },
    );
    final list = data is Map && data['items'] is List
        ? data['items'] as List
        : data is List
            ? data
            : const [];

    return list
        .whereType<Map>()
        .map((item) => CategoryStat.fromJson(item.cast<String, dynamic>()))
        .toList();
  }

  Future<List<DailyStat>> daily({
    required DateTime start,
    required DateTime end,
  }) async {
    final data = await _client.get(
      ApiEndpoints.statsDaily,
      queryParameters: {
        'start': AppDateUtils.apiDate(start),
        'end': AppDateUtils.apiDate(end),
      },
    );
    final list = data is Map && data['items'] is List
        ? data['items'] as List
        : data is List
            ? data
            : const [];

    return list
        .whereType<Map>()
        .map((item) => DailyStat.fromJson(item.cast<String, dynamic>()))
        .toList();
  }
}
