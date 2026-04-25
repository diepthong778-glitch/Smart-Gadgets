class MonthlyBudget {
  final int year;
  final int month;
  final int amount;
  final int spent;

  const MonthlyBudget({
    required this.year,
    required this.month,
    required this.amount,
    this.spent = 0,
  });

  double get progress {
    if (amount <= 0) {
      return 0;
    }
    return (spent / amount).clamp(0.0, 1.0);
  }

  int get remaining => amount - spent;

  factory MonthlyBudget.empty(DateTime month) {
    return MonthlyBudget(year: month.year, month: month.month, amount: 0);
  }

  factory MonthlyBudget.fromJson(Map<String, dynamic> json) {
    return MonthlyBudget(
      year: _readInt(json['year']),
      month: _readInt(json['month']),
      amount: _readInt(json['amount'] ?? json['budget']),
      spent: _readInt(json['spent'] ?? json['spentAmount']),
    );
  }

  static int _readInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
