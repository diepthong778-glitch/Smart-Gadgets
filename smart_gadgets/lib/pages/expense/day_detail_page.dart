import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money.dart';
import '../../models/expense.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/expense_photo_card.dart';
import '../../widgets/loading_view.dart';
import 'edit_expense_page.dart';

class DayDetailPage extends StatefulWidget {
  final AppDependencies dependencies;
  final DateTime date;

  const DayDetailPage({
    super.key,
    required this.dependencies,
    required this.date,
  });

  @override
  State<DayDetailPage> createState() => _DayDetailPageState();
}

class _DayDetailPageState extends State<DayDetailPage> {
  late Future<List<Expense>> _future;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Expense>> _load() {
    return widget.dependencies.expenseRepository.byDay(widget.date);
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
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
      _changed = true;
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }

        Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppDateUtils.shortDate(widget.date)),
        ),
        body: FutureBuilder<List<Expense>>(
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

            final expenses = snapshot.data ?? const <Expense>[];
            if (expenses.isEmpty) {
              return const EmptyView(
                title: 'Ngày này chưa có chi tiêu.',
                message: 'Các khoản chi theo ngày sẽ xuất hiện ở đây.',
              );
            }

            final total =
                expenses.fold<int>(0, (sum, expense) => sum + expense.amount);

            return RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tổng trong ngày',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatVnd(total),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...expenses.map(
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
      ),
    );
  }
}
