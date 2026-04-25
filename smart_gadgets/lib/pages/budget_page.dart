import 'package:flutter/material.dart';

import '../data/expense_db.dart';
import '../utils/money.dart';

class BudgetPage extends StatefulWidget {
  final DateTime month;

  const BudgetPage({
    super.key,
    required this.month,
  });

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  final _budgetController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  int _currentBudget = 0;

  @override
  void initState() {
    super.initState();
    _loadBudget();
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _loadBudget() async {
    final budget = await ExpenseDb.instance.getMonthlyBudget(
      year: widget.month.year,
      month: widget.month.month,
    );

    if (!mounted) return;

    setState(() {
      _currentBudget = budget;
      _budgetController.text = budget > 0 ? budget.toString() : '';
      _loading = false;
    });
  }

  Future<void> _saveBudget() async {
    final amount = parseVndInput(_budgetController.text);

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập ngân sách hợp lệ.')),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    await ExpenseDb.instance.setMonthlyBudget(
      year: widget.month.year,
      month: widget.month.month,
      amount: amount,
    );

    if (!mounted) return;

    setState(() {
      _saving = false;
      _currentBudget = amount;
    });

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final monthText = 'Tháng ${widget.month.month}/${widget.month.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ngân sách tháng'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.black,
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
                        _currentBudget > 0
                            ? formatVnd(_currentBudget)
                            : 'Chưa đặt ngân sách',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _budgetController,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(
                    labelText: 'Ngân sách tháng',
                    hintText: 'Ví dụ: 3000k hoặc 3000000',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _saveBudget,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  child: _saving
                      ? const CircularProgressIndicator()
                      : const Text('Lưu ngân sách'),
                ),
              ],
            ),
    );
  }
}