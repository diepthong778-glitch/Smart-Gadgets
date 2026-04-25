import 'package:dio/dio.dart';

import '../core/config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/utils/date_utils.dart';
import '../models/expense.dart';

class ExpenseApi {
  final ApiClient _client;

  ExpenseApi(this._client);

  Future<List<Expense>> list({
    String? query,
    String? category,
  }) async {
    final data = await _client.get(
      ApiEndpoints.expenses,
      queryParameters: {
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (category != null && category.trim().isNotEmpty) 'category': category,
      },
    );
    return _parseList(data);
  }

  Future<Expense> getById(String id) async {
    final data = await _client.get(ApiEndpoints.expense(id));
    return Expense.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<List<Expense>> byDay(DateTime date) async {
    final data = await _client.get(
      ApiEndpoints.expensesDay,
      queryParameters: {'date': AppDateUtils.apiDate(date)},
    );
    return _parseList(data);
  }

  Future<List<Expense>> byMonth(DateTime month) async {
    final data = await _client.get(
      ApiEndpoints.expensesMonth,
      queryParameters: {
        'year': month.year,
        'month': month.month,
      },
    );
    return _parseList(data);
  }

  Future<Expense> create(ExpenseInput input) async {
    final data = await _client.sendMultipart(
      ApiEndpoints.expenses,
      method: 'POST',
      formData: await _toFormData(input),
    );
    return Expense.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<Expense> update(String id, ExpenseInput input) async {
    final data = await _client.sendMultipart(
      ApiEndpoints.expense(id),
      method: 'PUT',
      formData: await _toFormData(input),
    );
    return Expense.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<void> delete(String id) {
    return _client.delete(ApiEndpoints.expense(id));
  }

  Future<FormData> _toFormData(ExpenseInput input) async {
    final fields = <String, dynamic>{
      'title': input.title,
      'amount': input.amount,
      'category': input.category,
      'note': input.note ?? '',
      'spentAt': input.spentAt.toIso8601String(),
    };

    if (input.imagePath != null && input.imagePath!.isNotEmpty) {
      fields['image'] = await MultipartFile.fromFile(input.imagePath!);
    } else if (input.imageBytes != null) {
      fields['image'] = MultipartFile.fromBytes(
        input.imageBytes!,
        filename: input.imageFileName ?? 'expense.jpg',
      );
    }

    return FormData.fromMap(fields);
  }

  List<Expense> _parseList(dynamic data) {
    final list = data is Map && data['items'] is List
        ? data['items'] as List
        : data is Map && data['expenses'] is List
            ? data['expenses'] as List
            : data is List
                ? data
                : const [];

    return list
        .whereType<Map>()
        .map((item) => Expense.fromJson(item.cast<String, dynamic>()))
        .toList();
  }
}
