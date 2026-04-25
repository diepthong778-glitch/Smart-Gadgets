import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/money.dart';
import '../../models/category_stat.dart';
import '../../models/daily_stat.dart';
import '../../models/expense_summary.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class StatisticsPage extends StatefulWidget {
  final AppDependencies dependencies;
  final DateTime month;

  const StatisticsPage({
    super.key,
    required this.dependencies,
    required this.month,
  });

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class StatisticsData {
  final ExpenseSummary summary;
  final List<CategoryStat> categories;
  final List<DailyStat> last7Days;

  const StatisticsData({
    required this.summary,
    required this.categories,
    required this.last7Days,
  });
}

class _StatisticsPageState extends State<StatisticsPage> {
  late Future<StatisticsData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<StatisticsData> _load() async {
    final summary = await widget.dependencies.statsRepository.summary(widget.month);
    final categories =
        await widget.dependencies.statsRepository.categories(widget.month);
    final last7Days = await widget.dependencies.statsRepository.last7Days();

    return StatisticsData(
      summary: summary,
      categories: categories,
      last7Days: last7Days,
    );
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thống kê')),
      body: FutureBuilder<StatisticsData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }

          if (snapshot.hasError) {
            final error = snapshot.error;
            return ErrorView(
              message: error is ApiException
                  ? error.message
                  : 'Đã có lỗi xảy ra. Vui lòng thử lại.',
              onRetry: _refresh,
            );
          }

          final data = snapshot.data;
          if (data == null) {
            return const EmptyView();
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              children: [
                _SummaryHero(summary: data.summary),
                const SizedBox(height: 18),
                _InsightCard(summary: data.summary),
                const SizedBox(height: 22),
                const Text(
                  '7 ngày gần nhất',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                _Last7DaysChart(stats: data.last7Days),
                const SizedBox(height: 22),
                const Text(
                  'Theo danh mục',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                if (data.categories.isEmpty)
                  const EmptyView(
                    title: 'Không có dữ liệu.',
                    message: 'Danh mục sẽ hiển thị khi bạn thêm chi tiêu.',
                  )
                else
                  ...data.categories.map(
                    (stat) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CategoryCard(
                        stat: stat,
                        maxAmount: data.categories
                            .map((item) => item.amount)
                            .fold<int>(0, (a, b) => a > b ? a : b),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryHero extends StatelessWidget {
  final ExpenseSummary summary;

  const _SummaryHero({required this.summary});

  @override
  Widget build(BuildContext context) {
    final overBudget =
        summary.monthlyBudget > 0 && summary.monthTotal > summary.monthlyBudget;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: overBudget
              ? [AppColors.danger, Colors.red.shade900]
              : [AppColors.ink, const Color(0xFF443B2A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chi tiêu tháng này',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(
              formatVnd(summary.monthTotal),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            summary.monthlyBudget > 0
                ? 'Ngân sách ${formatVnd(summary.monthlyBudget)}'
                : 'Chưa có ngân sách tháng',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final ExpenseSummary summary;

  const _InsightCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final budget = summary.monthlyBudget;
    final total = summary.monthTotal;
    final message = budget <= 0
        ? 'Bạn chưa đặt ngân sách. Hãy đặt một giới hạn mềm để kiểm soát tháng này tốt hơn.'
        : total > budget
            ? 'Bạn đã vượt ${formatVnd(total - budget)}. Các khoản nhỏ trong tuần này rất đáng xem lại.'
            : 'Bạn còn ${formatVnd(budget - total)}. Nhịp chi tiêu hiện tại vẫn đang ổn.';

    return AppCard(
      color: AppColors.surfaceWarm,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.insights_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(height: 1.35, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Last7DaysChart extends StatelessWidget {
  final List<DailyStat> stats;

  const _Last7DaysChart({required this.stats});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(7, (index) {
      final date = DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - index));
      return date;
    });
    final values = {
      for (final stat in stats)
        DateTime(stat.date.year, stat.date.month, stat.date.day): stat.amount,
    };
    final maxAmount = values.values.fold<int>(0, (a, b) => a > b ? a : b);

    return AppCard(
      child: SizedBox(
        height: 210,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: days.map((date) {
            final amount = values[date] ?? 0;
            final ratio = maxAmount == 0 ? 0.06 : amount / maxAmount;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      amount > 0 ? compactVnd(amount) : '',
                      style: const TextStyle(fontSize: 10),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      height: 126 * ratio,
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _weekday(date),
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _weekday(DateTime date) {
    const labels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return labels[date.weekday - 1];
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryStat stat;
  final int maxAmount;

  const _CategoryCard({
    required this.stat,
    required this.maxAmount,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxAmount <= 0 ? 0.0 : (stat.amount / maxAmount).clamp(0.0, 1.0);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                child: Icon(_icon(stat.category), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  stat.category,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                formatVnd(stat.amount),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              color: AppColors.ink,
              backgroundColor: AppColors.line,
            ),
          ),
        ],
      ),
    );
  }

  IconData _icon(String category) {
    switch (category) {
      case 'Ăn uống':
        return Icons.restaurant_rounded;
      case 'Di chuyển':
        return Icons.directions_bike_rounded;
      case 'Mua sắm':
        return Icons.shopping_bag_rounded;
      case 'Giải trí':
        return Icons.movie_rounded;
      case 'Học tập':
        return Icons.school_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
