import 'dart:io';

import 'package:flutter/material.dart';

import '../data/expense_db.dart';
import '../models/expense.dart';
import '../utils/money.dart';

class DayDetailPage extends StatefulWidget {
  final DateTime date;

  const DayDetailPage({
    super.key,
    required this.date,
  });

  @override
  State<DayDetailPage> createState() => _DayDetailPageState();
}

class _DayDetailPageState extends State<DayDetailPage> {
  late Future<List<Expense>> _futureExpenses;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  void _loadExpenses() {
    _futureExpenses = ExpenseDb.instance.getExpensesByDate(widget.date);
  }

  Future<void> _deleteExpense(Expense expense) async {
    if (expense.id == null) return;

    await ExpenseDb.instance.deleteExpense(expense.id!);

    if (!mounted) return;

    setState(() {
      _loadExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateText = '${widget.date.day}/${widget.date.month}/${widget.date.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiêu ngày $dateText'),
      ),
      body: FutureBuilder<List<Expense>>(
        future: _futureExpenses,
        builder: (context, snapshot) {
          final expenses = snapshot.data ?? [];
          final total = expenses.fold<int>(
            0,
            (sum, item) => sum + item.amount,
          );

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (expenses.isEmpty) {
            return const Center(
              child: Text('Ngày này chưa có chi tiêu nào.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng chi tiêu ngày này',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatVnd(total),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...expenses.map((expense) {
                final imagePath = expense.imagePath;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (imagePath != null && File(imagePath).existsSync())
                        Image.file(
                          File(imagePath),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    expense.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(expense.category),
                                  if (expense.note != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      expense.note!,
                                      style: const TextStyle(
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatVnd(expense.amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _deleteExpense(expense),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}