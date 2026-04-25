class CategoryStat {
  final String category;
  final int amount;
  final double percent;

  const CategoryStat({
    required this.category,
    required this.amount,
    this.percent = 0,
  });

  factory CategoryStat.fromJson(Map<String, dynamic> json) {
    return CategoryStat(
      category: json['category']?.toString() ?? 'Khác',
      amount: _readInt(json['amount'] ?? json['total']),
      percent: _readDouble(json['percent']),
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

  static double _readDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
