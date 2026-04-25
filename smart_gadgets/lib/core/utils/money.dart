import 'package:intl/intl.dart';

final _vndFormatter = NumberFormat.currency(
  locale: 'vi_VN',
  symbol: '₫',
  decimalDigits: 0,
);

String formatVnd(int amount) {
  return _vndFormatter.format(amount);
}

int parseVndInput(String input) {
  final normalized = input.trim().toLowerCase().replaceAll(',', '.');
  if (normalized.isEmpty) {
    return 0;
  }

  final multiplier = normalized.endsWith('tr')
      ? 1000000
      : normalized.endsWith('k')
          ? 1000
          : 1;

  final numericText = normalized
      .replaceAll('tr', '')
      .replaceAll('k', '')
      .replaceAll('₫', '')
      .replaceAll('vnd', '')
      .trim();

  if (numericText.isEmpty) {
    return 0;
  }

  if (multiplier == 1) {
    final digitsOnly = numericText.replaceAll('.', '');
    return int.tryParse(digitsOnly) ?? 0;
  }

  final value = double.tryParse(numericText);
  if (value == null || value.isNaN || value.isInfinite) {
    return 0;
  }

  return (value * multiplier).round();
}

String compactVnd(int amount) {
  if (amount >= 1000000) {
    final value = amount / 1000000;
    return '${value.toStringAsFixed(value >= 10 ? 0 : 1)}tr';
  }

  if (amount >= 1000) {
    return '${(amount / 1000).round()}k';
  }

  return amount.toString();
}
