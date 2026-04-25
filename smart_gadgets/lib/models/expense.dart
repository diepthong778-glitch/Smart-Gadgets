import 'dart:typed_data';

class Expense {
  final String id;
  final String title;
  final int amount;
  final String category;
  final String? note;
  final String? imageUrl;
  final DateTime spentAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    this.note,
    this.imageUrl,
    required this.spentAt,
    required this.createdAt,
    this.updatedAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      amount: _readInt(json['amount']),
      category: json['category']?.toString() ?? 'Khác',
      note: json['note']?.toString(),
      imageUrl: (json['imageUrl'] ?? json['photoUrl'])?.toString(),
      spentAt: _readDate(json['spentAt']) ?? DateTime.now(),
      createdAt: _readDate(json['createdAt']) ?? DateTime.now(),
      updatedAt: _readDate(json['updatedAt']),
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

  static DateTime? _readDate(dynamic value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}

class ExpenseInput {
  final String title;
  final int amount;
  final String category;
  final String? note;
  final DateTime spentAt;
  final String? imagePath;
  final Uint8List? imageBytes;
  final String? imageFileName;

  const ExpenseInput({
    required this.title,
    required this.amount,
    required this.category,
    this.note,
    required this.spentAt,
    this.imagePath,
    this.imageBytes,
    this.imageFileName,
  });
}
