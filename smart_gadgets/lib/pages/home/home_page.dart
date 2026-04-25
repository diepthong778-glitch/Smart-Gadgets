import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/money.dart';
import '../../models/expense.dart';
import '../../models/expense_summary.dart';
import '../../models/monthly_budget.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/expense_photo_card.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/money_card.dart';
import '../budget/budget_page.dart';
import '../expense/add_expense_page.dart';
import '../expense/day_detail_page.dart';
import '../expense/edit_expense_page.dart';

class HomePage extends StatefulWidget {
  final AppDependencies dependencies;

  const HomePage({
    super.key,
    required this.dependencies,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class HomeData {
  final ExpenseSummary summary;
  final MonthlyBudget budget;
  final List<Expense> expenses;
  final Map<int, int> dayTotals;

  const HomeData({
    required this.summary,
    required this.budget,
    required this.expenses,
    required this.dayTotals,
  });
}

class _HomePageState extends State<HomePage> {
  late DateTime _month;
  late Future<HomeData> _future;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _future = _load();
  }

  Future<HomeData> _load() async {
    final summary = await widget.dependencies.statsRepository.summary(_month);
    final budget = await widget.dependencies.budgetRepository.getMonth(_month);
    final expenses = await widget.dependencies.expenseRepository.byMonth(_month);
    final dayTotals = <int, int>{};

    for (final expense in expenses) {
      dayTotals[expense.spentAt.day] =
          (dayTotals[expense.spentAt.day] ?? 0) + expense.amount;
    }

    return HomeData(
      summary: summary,
      budget: MonthlyBudget(
        year: budget.year == 0 ? _month.year : budget.year,
        month: budget.month == 0 ? _month.month : budget.month,
        amount: budget.amount == 0 ? summary.monthlyBudget : budget.amount,
        spent: summary.monthTotal,
      ),
      expenses: expenses,
      dayTotals: dayTotals,
    );
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  void _changeMonth(int offset) {
    setState(() {
      _month = DateTime(_month.year, _month.month + offset);
      _future = _load();
    });
  }

  Future<void> _openAdd() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddExpensePage(dependencies: widget.dependencies),
      ),
    );

    if (changed == true) {
      _refresh();
    }
  }

  Future<void> _openEdit(Expense expense) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditExpensePage(
          dependencies: widget.dependencies,
          expense: expense,
        ),
      ),
    );

    if (changed == true) {
      _refresh();
    }
  }

  Future<void> _openBudget() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BudgetPage(
          dependencies: widget.dependencies,
          month: _month,
        ),
      ),
    );

    if (changed == true) {
      _refresh();
    }
  }

  Future<void> _openDay(DateTime date) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DayDetailPage(
          dependencies: widget.dependencies,
          date: date,
        ),
      ),
    );

    if (changed == true) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.dependencies.authRepository.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Xin chào${user?.fullName.isNotEmpty == true ? ', ${user!.fullName}' : ''}'),
            const Text(
              'Hôm nay mình ghi lại gì?',
              style: TextStyle(
                color: AppColors.mutedInk,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.camera_alt_rounded),
        label: const Text('Thêm chi tiêu'),
      ),
      body: FutureBuilder<HomeData>(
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
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
              children: [
                _MonthHero(
                  month: _month,
                  total: data.summary.monthTotal,
                  onPrevious: () => _changeMonth(-1),
                  onNext: () => _changeMonth(1),
                ),
                const SizedBox(height: 16),
                _BudgetCard(
                  budget: data.budget,
                  onEdit: _openBudget,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: MoneyCard(
                        label: 'Hôm nay',
                        value: formatVnd(data.summary.todayTotal),
                        icon: Icons.today_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MoneyCard(
                        label: 'Tuần này',
                        value: formatVnd(data.summary.weekTotal),
                        icon: Icons.calendar_view_week_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _SectionTitle(
                  title: 'Lịch chi tiêu',
                  actionLabel: null,
                  onAction: null,
                ),
                const SizedBox(height: 10),
                _MonthCalendar(
                  month: _month,
                  dayTotals: data.dayTotals,
                  onTapDay: _openDay,
                ),
                const SizedBox(height: 24),
                _SectionTitle(
                  title: 'Gần đây',
                  actionLabel: 'Thêm',
                  onAction: _openAdd,
                ),
                const SizedBox(height: 10),
                if (data.expenses.isEmpty)
                  const AppCard(
                    child: EmptyView(
                      title: 'Chưa có khoản chi nào.',
                      message: 'Chụp bữa ăn, ly cà phê hoặc món đồ bạn vừa mua.',
                      icon: Icons.add_a_photo_rounded,
                    ),
                  )
                else
                  ...data.expenses.take(8).map(
                        (expense) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ExpensePhotoCard(
                            expense: expense,
                            onTap: () => _openEdit(expense),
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

class _MonthHero extends StatelessWidget {
  final DateTime month;
  final int total;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthHero({
    required this.month,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.ink, Color(0xFF443B2A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tổng chi tiêu tháng',
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          FittedBox(
            child: Text(
              formatVnd(total),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Tháng ${month.month}/${month.year}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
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

class _BudgetCard extends StatelessWidget {
  final MonthlyBudget budget;
  final VoidCallback onEdit;

  const _BudgetCard({
    required this.budget,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final overBudget = budget.amount > 0 && budget.spent > budget.amount;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ngân sách tháng',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.tune_rounded),
                tooltip: 'Chỉnh ngân sách',
              ),
            ],
          ),
          Text(
            budget.amount > 0
                ? '${formatVnd(budget.spent)} / ${formatVnd(budget.amount)}'
                : 'Chưa đặt ngân sách',
            style: const TextStyle(color: AppColors.mutedInk),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: budget.progress,
              minHeight: 10,
              color: overBudget ? AppColors.danger : AppColors.ink,
              backgroundColor: AppColors.line,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            budget.amount <= 0
                ? 'Đặt ngân sách để app theo dõi mức chi tiêu giúp bạn.'
                : overBudget
                    ? 'Đã vượt ${formatVnd(budget.remaining.abs())}.'
                    : 'Còn lại ${formatVnd(budget.remaining)}.',
            style: TextStyle(
              color: overBudget ? AppColors.danger : AppColors.mutedInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionTitle({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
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
    final leading = firstDay.weekday - 1;
    const weekDays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: weekDays
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(
                          color: AppColors.mutedInk,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leading + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              if (index < leading) {
                return const SizedBox();
              }

              final day = index - leading + 1;
              final total = dayTotals[day] ?? 0;
              final hasExpense = total > 0;
              final date = DateTime(month.year, month.month, day);

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onTapDay(date),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: hasExpense ? AppColors.ink : AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          color: hasExpense ? Colors.white : AppColors.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasExpense ? compactVnd(total) : '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: hasExpense ? Colors.white70 : AppColors.mutedInk,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
