import 'package:flutter/material.dart';
import 'budget_page.dart';
import 'statistics_page.dart';
import '../data/expense_db.dart';
import '../models/expense.dart';
import '../utils/money.dart';
import 'add_expense_page.dart';
import 'day_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class MonthSummary {
  final List<Expense> expenses;
  final int todayTotal;
  final int weekTotal;
  final int monthTotal;
  final int monthlyBudget;
  final Map<int, int> dayTotals;

  MonthSummary({
    required this.expenses,
    required this.todayTotal,
    required this.weekTotal,
    required this.monthTotal,
    required this.monthlyBudget,
    required this.dayTotals,
  });
}
class _HomePageState extends State<HomePage> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  late Future<MonthSummary> _futureSummary;

  @override
  void initState() {
    super.initState();
    _futureSummary = _loadSummary();
  }

  DateTime _startOfWeek(DateTime date) {
    final onlyDate = DateTime(date.year, date.month, date.day);
    return onlyDate.subtract(Duration(days: onlyDate.weekday - 1));
  }

  Future<MonthSummary> _loadSummary() async {
    final now = DateTime.now();
    final weekStart = _startOfWeek(now);
    final weekEnd = weekStart.add(const Duration(days: 7));

    final expenses = await ExpenseDb.instance.getExpensesByMonth(_selectedMonth);
    final todayTotal = await ExpenseDb.instance.getTotalByDate(now);
    final weekTotal = await ExpenseDb.instance.getTotalBetween(weekStart, weekEnd);
    final monthTotal = await ExpenseDb.instance.getTotalByMonth(_selectedMonth);
    final monthlyBudget = await ExpenseDb.instance.getMonthlyBudget(_selectedMonth);

    final Map<int, int> dayTotals = {};

    for (final expense in expenses) {
      final day = expense.spentAt.day;
      dayTotals[day] = (dayTotals[day] ?? 0) + expense.amount;
    }

    return MonthSummary(
      expenses: expenses,
      todayTotal: todayTotal,
      weekTotal: weekTotal,
      monthTotal: monthTotal,
      monthlyBudget: monthlyBudget,
      dayTotals: dayTotals,
    );
  }

  void _refresh() {
    setState(() {
      _futureSummary = _loadSummary();
    });
  }

  Future<void> _openAddPage() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpensePage(),
      ),
    );

    if (result == true) {
      _refresh();
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
      _futureSummary = _loadSummary();
    });
  }

  Future<void> _openDayDetail(DateTime date) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DayDetailPage(date: date),
      ),
    );

    _refresh();
  }
  Future<void> _openBudgetPage() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BudgetPage(month: _selectedMonth),
      ),
    );

    if (result == true) {
      _refresh();
    }
  }

Future<void> _openStatisticsPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StatisticsPage(month: _selectedMonth),
      ),
    );

    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final monthTitle = 'Tháng ${_selectedMonth.month}/${_selectedMonth.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Gadgets',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPage,
        icon: const Icon(Icons.add_a_photo_rounded),
        label: const Text('Thêm'),
      ),
      body: FutureBuilder<MonthSummary>(
        future: _futureSummary,
        builder: (context, snapshot) {
          final summary = snapshot.data;

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (summary == null) {
            return const Center(child: Text('Không tải được dữ liệu.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _HeroCard(
                  monthTitle: monthTitle,
                  total: summary.monthTotal,
                  onPrevious: () => _changeMonth(-1),
                  onNext: () => _changeMonth(1),
                ),
                const SizedBox(height: 14),
                _BudgetProgressCard(
                  spent: summary.monthTotal,
                  budget: summary.monthlyBudget,
                  onSetBudget: _openBudgetPage,
                ),
                Row(
                  children: [
                    Expanded(
                      child: _SmallStatCard(
                        label: 'Hôm nay',
                        value: formatVnd(summary.todayTotal),
                        icon: Icons.today_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SmallStatCard(
                        label: 'Tuần này',
                        value: formatVnd(summary.weekTotal),
                        icon: Icons.calendar_view_week_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Lịch chi tiêu',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                _WeekHeader(),
                const SizedBox(height: 8),
                _MonthCalendar(
                  month: _selectedMonth,
                  dayTotals: summary.dayTotals,
                  onTapDay: _openDayDetail,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Gần đây',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (summary.expenses.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text('Chưa có chi tiêu nào trong tháng này.'),
                    ),
                  )
                else
                  ...summary.expenses.take(8).map((expense) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(expense.spentAt.day.toString()),
                        ),
                        title: Text(
                          expense.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(expense.category),
                        trailing: Text(
                          formatVnd(expense.amount),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        onTap: () => _openDayDetail(expense.spentAt),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String monthTitle;
  final int total;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _HeroCard({
    required this.monthTitle,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tổng chi tiêu tháng',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            formatVnd(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Center(
                  child: Text(
                    monthTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SmallStatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekHeader extends StatelessWidget {
  final List<String> days = const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: days.map((day) {
        return Expanded(
          child: Center(
            child: Text(
              day,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black54,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  final DateTime month;
  final Map<int, int> dayTotals;
  final void Function(DateTime date) onTapDay;

  const _MonthCalendar({
    required this.month,
    required this.dayTotals,
    required this.onTapDay,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final firstDay = DateTime(month.year, month.month, 1);
    final leadingEmptyCells = firstDay.weekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        if (index < leadingEmptyCells) {
          return const SizedBox();
        }

        final day = index - leadingEmptyCells + 1;
        final total = dayTotals[day] ?? 0;
        final hasExpense = total > 0;
        final date = DateTime(month.year, month.month, day);

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onTapDay(date),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: hasExpense ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day.toString(),
                  style: TextStyle(
                    color: hasExpense ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                if (hasExpense)
                  Text(
                    _compactMoney(total),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  const Text(
                    '-',
                    style: TextStyle(
                      color: Colors.black26,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _compactMoney(int amount) {
    if (amount >= 1000000) {
      final value = amount / 1000000;
      return '${value.toStringAsFixed(value >= 10 ? 0 : 1)}tr';
    }

    if (amount >= 1000) {
      return '${(amount / 1000).round()}k';
    }

    return amount.toString();
  }
}

class _BudgetProgressCard extends StatelessWidget {
  final int spent;
  final int budget;
  final VoidCallback onSetBudget;

  const _BudgetProgressCard({
    required this.spent,
    required this.budget,
    required this.onSetBudget,
  });

  @override
  Widget build(BuildContext context) {
    final hasBudget = budget > 0;
    final isOverBudget = hasBudget && spent > budget;
    final percent = hasBudget ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final remaining = budget - spent;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOverBudget ? Colors.red.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isOverBudget ? Colors.red.shade200 : Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings_rounded),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Ngân sách tháng',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              TextButton(
                onPressed: onSetBudget,
                child: Text(hasBudget ? 'Sửa' : 'Đặt'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (!hasBudget)
            const Text(
              'Bạn chưa đặt ngân sách. Hãy đặt mức chi tiêu tối đa cho tháng này.',
              style: TextStyle(color: Colors.black54),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Đã tiêu: ${formatVnd(spent)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '${((spent / budget) * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isOverBudget ? Colors.red : Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 10,
                backgroundColor: Colors.black12,
                color: isOverBudget ? Colors.red : Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isOverBudget
                  ? 'Bạn đã vượt ngân sách ${formatVnd(spent - budget)}.'
                  : 'Còn lại ${formatVnd(remaining)} trong tháng này.',
              style: TextStyle(
                color: isOverBudget ? Colors.red : Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}