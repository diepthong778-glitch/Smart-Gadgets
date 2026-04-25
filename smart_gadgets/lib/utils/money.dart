import 'package:intl/intl.dart';

final NumberFormat vndFormatter = NumberFormat.currency(
  locale: 'vi_VN',
  symbol: '₫',
  decimalDigits: 0,
);

String formatVnd(int amount) {
  return vndFormatter.format(amount);
}

int parseVndInput(String input) {
  final raw = input.trim().toLowerCase();

  if (raw.endsWith('k')) {
    final numberPart = raw.replaceAll('k', '').trim();
    final value = double.tryParse(numberPart.replaceAll(',', '.')) ?? 0;
    return (value * 1000).round();
  }

  final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(digitsOnly) ?? 0;
}