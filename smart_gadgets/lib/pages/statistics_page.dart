import 'package:flutter/material.dart';

import '../data/expense_db.dart';
import '../utils/money.dart';

class StatisticsPage extends StatefulWidget {
  final DateTime month;

  const StatisticsPage({
    super.key,
    required this.month,
  });

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class StatisticsData {
  final int monthTotal;
  final int monthBudget;
  final Map<String, int> categoryTotals;
  final Map<DateTime, int> last7Days;

  StatisticsData({
    required this.monthTotal,
    required this.monthBudget,
    required this.categoryTotals,
    required this.last7Days,
  });
}

class _StatisticsPageState extends State<StatisticsPage> {
  late Future<StatisticsData> _futureData;

  @override
  void initState() {
    super.initState();
    _futureData = _loadData();
  }

  Future<StatisticsData> _loadData() async {
    final now = DateTime.now();
    final start7Days = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));
    final end = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));

    final monthTotal = await ExpenseDb.instance.getTotalByMonth(widget.month);
    final monthBudget = await ExpenseDb.instance.getMonthlyBudget(
      year: widget.month.year,
      month: widget.month.month,
    );
    final categoryTotals =
        await ExpenseDb.instance.getCategoryTotalsByMonth(widget.month);
    final last7Days =
        await ExpenseDb.instance.getDailyTotalsBetween(start7Days, end);

    return StatisticsData(
      monthTotal: monthTotal,
      monthBudget: monthBudget,
      categoryTotals: categoryTotals,
      last7Days: last7Days,
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthText = 'Tháng ${widget.month.month}/${widget.month.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê chi tiêu'),
      ),
      body: FutureBuilder<StatisticsData>(
        future: _futureData,
        builder: (context, snapshot) {
          final data = snapshot.data;

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (data == null) {
            return const Center(child: Text('Không tải được thống kê.'));
          }

          final percent = data.monthBudget <= 0
              ? 0.0
              : (data.monthTotal / data.monthBudget).clamp(0.0, 1.5);

          final isOverBudget =
              data.monthBudget > 0 && data.monthTotal > data.monthBudget;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: isOverBudget ? Colors.red.shade900 : Colors.black,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monthText,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatVnd(data.monthTotal),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.monthBudget > 0
                          ? 'Ngân sách: ${formatVnd(data.monthBudget)}'
                          : 'Bạn chưa đặt ngân sách tháng này',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: percent > 1 ? 1 : percent,
                        minHeight: 10,
                        backgroundColor: Colors.white24,
                        color: isOverBudget ? Colors.redAccent : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _budgetMessage(data.monthTotal, data.monthBudget),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                '7 ngày gần nhất',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              _Last7DaysChart(data: data.last7Days),
              const SizedBox(height: 24),
              const Text(
                'Chi tiêu theo danh mục',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (data.categoryTotals.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text('Chưa có dữ liệu danh mục.'),
                  ),
                )
              else
                ...data.categoryTotals.entries.map((entry) {
                  final maxValue = data.categoryTotals.values.reduce(
                    (a, b) => a > b ? a : b,
                  );

                  final progress =
                      maxValue == 0 ? 0.0 : entry.value / maxValue;

                  return _CategoryStatCard(
                    category: entry.key,
                    amount: entry.value,
                    progress: progress,
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  String _budgetMessage(int total, int budget) {
    if (budget <= 0) {
      return 'Hãy đặt ngân sách để app theo dõi mức chi tiêu giúp bạn.';
    }

    if (total > budget) {
      final over = total - budget;
      return 'Bạn đã vượt ngân sách ${formatVnd(over)}.';
    }

    final remaining = budget - total;
    return 'Bạn còn lại ${formatVnd(remaining)} trong tháng này.';
  }
}

class _Last7DaysChart extends StatelessWidget {
  final Map<DateTime, int> data;

  const _Last7DaysChart({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (index) {
      final date = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - index));
      return date;
    });

    final values = days.map((date) => data[date] ?? 0).toList();
    final maxValue = values.isEmpty
        ? 0
        : values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
      ),
      height: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: days.map((date) {
          final value = data[date] ?? 0;
          final ratio = maxValue == 0 ? 0.05 : value / maxValue;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    value > 0 ? _compactMoney(value) : '',
                    style: const TextStyle(fontSize: 10),
                  ),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 120 * ratio,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _dayLabel(date),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _dayLabel(DateTime date) {
    switch (date.weekday) {
      case 1:
        return 'T2';
      case 2:
        return 'T3';
      case 3:
        return 'T4';
      case 4:
        return 'T5';
      case 5:
        return 'T6';
      case 6:
        return 'T7';
      case 7:
        return 'CN';
      default:
        return '';
    }
  }

  String _compactMoney(int amount) {
    if (amount >= 1000000) {
      final value = amount / 1000000;
      return '${value.toStringAsFixed(1)}tr';
    }

    if (amount >= 1000) {
      return '${(amount / 1000).round()}k';
    }

    return amount.toString();
  }
}

class _CategoryStatCard extends StatelessWidget {
  final String category;
  final int amount;
  final double progress;

  const _CategoryStatCard({
    required this.category,
    required this.amount,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CategoryIcon(category: category),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                formatVnd(amount),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.black12,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  final String category;

  const _CategoryIcon({
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;

    switch (category) {
      case 'Ăn uống':
        icon = Icons.restaurant_rounded;
        break;
      case 'Di chuyển':
        icon = Icons.directions_bike_rounded;
        break;
      case 'Mua sắm':
        icon = Icons.shopping_bag_rounded;
        break;
      case 'Giải trí':
        icon = Icons.movie_rounded;
        break;
      case 'Học tập':
        icon = Icons.school_rounded;
        break;
      default:
        icon = Icons.category_rounded;
    }

    return CircleAvatar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      child: Icon(icon, size: 20),
    );
  }
}