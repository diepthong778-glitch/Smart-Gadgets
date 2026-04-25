import 'package:intl/intl.dart';

class AppDateUtils {
  static final _apiDate = DateFormat('yyyy-MM-dd');
  static final _shortDate = DateFormat('dd/MM/yyyy');

  static String apiDate(DateTime date) {
    return _apiDate.format(date);
  }

  static String shortDate(DateTime date) {
    return _shortDate.format(date);
  }

  static DateTime startOfWeek(DateTime date) {
    final onlyDate = DateTime(date.year, date.month, date.day);
    return onlyDate.subtract(Duration(days: onlyDate.weekday - 1));
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
