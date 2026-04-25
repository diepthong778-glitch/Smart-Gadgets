import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/money.dart';
import '../../models/monthly_budget.dart';
import '../../widgets/app_button.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class BudgetPage extends StatefulWidget {
  final AppDependencies dependencies;
  final DateTime month;

  const BudgetPage({
    super.key,
    required this.dependencies,
    required this.month,
  });

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final _controller = TextEditingController();
  late Future<MonthlyBudget> _future;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<MonthlyBudget> _load() async {
    final budget = await widget.dependencies.budgetRepository.getMonth(widget.month);
    _controller.text = budget.amount <= 0 ? '' : budget.amount.toString();
    return budget;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseVndInput(_controller.text);
    if (amount < 0) {
      setState(() => _error = 'Ngân sách không hợp lệ.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.dependencies.budgetRepository.updateMonth(
        month: widget.month,
        amount: amount,
      );

      if (!mounted) {
        return;
      }

      Navigator.pop(context, true);
    } catch (error) {
      setState(() {
        _error = error is ApiException
            ? error.message
            : 'Đã có lỗi xảy ra. Vui lòng thử lại.';
      });
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ngân sách')),
      body: FutureBuilder<MonthlyBudget>(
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
              onRetry: () => setState(() => _future = _load()),
            );
          }

          final budget = snapshot.data ?? MonthlyBudget.empty(widget.month);
          final overBudget = budget.amount > 0 && budget.spent > budget.amount;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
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
                    Text(
                      'Tháng ${widget.month.month}/${widget.month.year}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      budget.amount > 0
                          ? formatVnd(budget.amount)
                          : 'Chưa đặt ngân sách',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: budget.progress,
                        minHeight: 10,
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      budget.amount <= 0
                          ? 'Nhập ngân sách để app theo dõi tiến độ chi tiêu.'
                          : overBudget
                              ? 'Đã vượt ${formatVnd(budget.remaining.abs())}.'
                              : 'Còn lại ${formatVnd(budget.remaining)}.',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  labelText: 'Ngân sách tháng',
                  hintText: 'Ví dụ: 5tr, 3500000',
                  prefixIcon: Icon(Icons.savings_outlined),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AppButton(
                label: 'Lưu ngân sách',
                loading: _saving,
                icon: Icons.done_rounded,
                onPressed: _save,
              ),
            ],
          );
        },
      ),
    );
  }
}
