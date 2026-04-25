class ExpenseSummary {
  final int todayTotal;
  final int weekTotal;
  final int monthTotal;
  final int monthlyBudget;

  const ExpenseSummary({
    required this.todayTotal,
    required this.weekTotal,
    required this.monthTotal,
    required this.monthlyBudget,
  });

  factory ExpenseSummary.fromJson(Map<String, dynamic> json) {
    return ExpenseSummary(
      todayTotal: _readInt(json['todayTotal']),
      weekTotal: _readInt(json['weekTotal']),
      monthTotal: _readInt(json['monthTotal'] ?? json['total']),
      monthlyBudget: _readInt(json['monthlyBudget'] ?? json['budget']),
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
