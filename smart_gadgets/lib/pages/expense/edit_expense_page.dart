import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app_dependencies.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/money.dart';
import '../../core/utils/validators.dart';
import '../../models/expense.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class EditExpensePage extends StatefulWidget {
  final AppDependencies dependencies;
  final Expense expense;

  const EditExpensePage({
    super.key,
    required this.dependencies,
    required this.expense,
  });

  @override
  State<EditExpensePage> createState() => _EditExpensePageState();
}

class _EditExpensePageState extends State<EditExpensePage> {
  static const _categories = [
    'Ăn uống',
    'Di chuyển',
    'Mua sắm',
    'Giải trí',
    'Học tập',
    'Khác',
  ];

  final _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  late Future<Expense> _future;
  late DateTime _spentAt;
  String _category = _categories.first;
  XFile? _newImage;
  Uint8List? _newImageBytes;
  bool _saving = false;
  bool _deleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _applyExpense(widget.expense);
    _future = _loadFresh();
  }

  Future<Expense> _loadFresh() async {
    final fresh =
        await widget.dependencies.expenseRepository.getById(widget.expense.id);
    _applyExpense(fresh);
    return fresh;
  }

  void _applyExpense(Expense expense) {
    _titleController.text = expense.title;
    _amountController.text = expense.amount.toString();
    _noteController.text = expense.note ?? '';
    _category = _categories.contains(expense.category)
        ? expense.category
        : _categories.last;
    _spentAt = expense.spentAt;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );

    if (image != null) {
      final bytes = kIsWeb ? await image.readAsBytes() : null;
      setState(() {
        _newImage = image;
        _newImageBytes = bytes;
      });
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _spentAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );

    if (date != null) {
      setState(() => _spentAt = DateTime(date.year, date.month, date.day));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = parseVndInput(_amountController.text);
    if (amount <= 0) {
      setState(() => _error = 'Số tiền không hợp lệ.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.dependencies.expenseRepository.update(
        widget.expense.id,
        ExpenseInput(
          title: _titleController.text.trim(),
          amount: amount,
          category: _category,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          spentAt: _spentAt,
          imagePath: kIsWeb ? null : _newImage?.path,
          imageBytes: kIsWeb ? _newImageBytes : null,
          imageFileName: _newImage?.name,
        ),
      );

      if (!mounted) {
        return;
      }

      Navigator.pop(context, true);
    } catch (error) {
      setState(() {
        _error = error is ApiException
            ? error.message
            : 'Lưu chi tiêu thất bại.';
      });
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa khoản chi?'),
          content: const Text('Hành động này không thể hoàn tác.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    setState(() => _deleting = true);

    try {
      await widget.dependencies.expenseRepository.delete(widget.expense.id);
      if (!mounted) {
        return;
      }
      Navigator.pop(context, true);
    } catch (error) {
      setState(() {
        _error = error is ApiException
            ? error.message
            : 'Đã có lỗi xảy ra. Vui lòng thử lại.';
      });
    } finally {
      if (mounted) {
        setState(() => _deleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Expense>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: LoadingView());
        }

        if (snapshot.hasError) {
          final error = snapshot.error;
          return Scaffold(
            appBar: AppBar(title: const Text('Sửa chi tiêu')),
            body: ErrorView(
              message: error is ApiException
                  ? error.message
                  : 'Đã có lỗi xảy ra. Vui lòng thử lại.',
              onRetry: () => setState(() => _future = _loadFresh()),
            ),
          );
        }

        final expense = snapshot.data ?? widget.expense;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Sửa chi tiêu'),
            actions: [
              IconButton(
                onPressed: _deleting ? null : _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Xóa',
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              children: [
                _EditPhoto(
                  imageUrl: expense.imageUrl,
                  newImage: _newImage,
                  newImageBytes: _newImageBytes,
                  onTap: _pickImage,
                ),
                const SizedBox(height: 18),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _titleController,
                        label: 'Tên khoản chi',
                        prefixIcon: const Icon(Icons.edit_note_rounded),
                        validator: (value) => Validators.requiredText(
                          value,
                          'Nhập tên khoản chi.',
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _amountController,
                        label: 'Số tiền',
                        keyboardType: TextInputType.text,
                        prefixIcon: const Icon(Icons.payments_outlined),
                        validator: (value) => parseVndInput(value ?? '') <= 0
                            ? 'Nhập số tiền hợp lệ.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _category,
                        decoration: const InputDecoration(
                          labelText: 'Danh mục',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: _categories
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      ListTile(
                        tileColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                          side: const BorderSide(color: AppColors.line),
                        ),
                        leading: const Icon(Icons.event_rounded),
                        title: const Text('Ngày chi tiêu'),
                        subtitle: Text(AppDateUtils.shortDate(_spentAt)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _noteController,
                        label: 'Ghi chú',
                        maxLines: 3,
                        prefixIcon: const Icon(Icons.notes_rounded),
                      ),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                AppButton(
                  label: _deleting ? 'Đang xóa...' : 'Lưu thay đổi',
                  loading: _saving || _deleting,
                  icon: Icons.done_rounded,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EditPhoto extends StatelessWidget {
  final String? imageUrl;
  final XFile? newImage;
  final Uint8List? newImageBytes;
  final VoidCallback onTap;

  const _EditPhoto({
    required this.imageUrl,
    required this.newImage,
    required this.newImageBytes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: Container(
        height: 230,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (newImage != null)
              _PickedImagePreview(image: newImage!, imageBytes: newImageBytes)
            else if (imageUrl != null && imageUrl!.isNotEmpty)
              CachedNetworkImage(imageUrl: imageUrl!, fit: BoxFit.cover)
            else
              const Center(
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
            Positioned(
              right: 14,
              bottom: 14,
              child: FilledButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.image_rounded),
                label: const Text('Đổi ảnh'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickedImagePreview extends StatelessWidget {
  final XFile image;
  final Uint8List? imageBytes;

  const _PickedImagePreview({
    required this.image,
    required this.imageBytes,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Image.memory(
        imageBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }

    return Image.network(
      image.path,
      fit: BoxFit.cover,
      width: double.infinity,
    );
  }
}
