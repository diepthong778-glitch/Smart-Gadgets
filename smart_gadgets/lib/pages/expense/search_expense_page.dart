import 'dart:async';

import 'package:flutter/material.dart';

import '../../app_dependencies.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../models/expense.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/expense_photo_card.dart';
import '../../widgets/loading_view.dart';
import 'edit_expense_page.dart';

class SearchExpensePage extends StatefulWidget {
  final AppDependencies dependencies;

  const SearchExpensePage({
    super.key,
    required this.dependencies,
  });

  @override
  State<SearchExpensePage> createState() => _SearchExpensePageState();
}

class _SearchExpensePageState extends State<SearchExpensePage> {
  static const _categories = [
    'Tất cả',
    'Ăn uống',
    'Di chuyển',
    'Mua sắm',
    'Giải trí',
    'Học tập',
    'Khác',
  ];

  final _controller = TextEditingController();
  Timer? _debounce;
  List<Expense> _results = [];
  bool _loading = true;
  String? _error;
  String _category = _categories.first;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 420), _search);
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await widget.dependencies.expenseRepository.list(
        query: _controller.text,
        category: _category == 'Tất cả' ? null : _category,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _results = data;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error is ApiException
            ? error.message
            : 'Đã có lỗi xảy ra. Vui lòng thử lại.';
        _loading = false;
      });
    }
  }

  Future<void> _openEdit(Expense expense) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditExpensePage(
          dependencies: widget.dependencies,
          expense: expense,
        ),
      ),
    );

    if (changed == true) {
      _search();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: TextField(
              controller: _controller,
              onChanged: (_) => _onSearchChanged(),
              decoration: const InputDecoration(
                hintText: 'Tìm món ăn, ghi chú, danh mục...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = category == _category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _category = category);
                    _search();
                  },
                  selectedColor: AppColors.ink,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                );
              },
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemCount: _categories.length,
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_loading) {
      return const LoadingView(message: 'Đang tìm kiếm...');
    }

    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _search);
    }

    if (_results.isEmpty) {
      return const EmptyView(
        title: 'Không có dữ liệu.',
        message: 'Thử từ khóa khác hoặc chọn danh mục khác.',
        icon: Icons.search_off_rounded,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      itemBuilder: (context, index) {
        final expense = _results[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ExpensePhotoCard(
            expense: expense,
            onTap: () => _openEdit(expense),
          ),
        );
      },
      itemCount: _results.length,
    );
  }
}
