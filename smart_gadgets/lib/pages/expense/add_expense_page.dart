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

class AddExpensePage extends StatefulWidget {
  final AppDependencies dependencies;

  const AddExpensePage({
    super.key,
    required this.dependencies,
  });

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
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
  String _category = _categories.first;
  DateTime _spentAt = DateTime.now();
  XFile? _image;
  Uint8List? _imageBytes;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 82,
      maxWidth: 1600,
    );

    if (image != null) {
      final bytes = kIsWeb ? await image.readAsBytes() : null;
      setState(() {
        _image = image;
        _imageBytes = bytes;
      });
    }
  }

  Future<void> _showImageSource() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded),
                  title: const Text('Chụp ảnh'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: const Text('Chọn từ thư viện'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _spentAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );

    if (date != null) {
      setState(() {
        _spentAt = DateTime(
          date.year,
          date.month,
          date.day,
          _spentAt.hour,
          _spentAt.minute,
        );
      });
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
      await widget.dependencies.expenseRepository.create(
        ExpenseInput(
          title: _titleController.text.trim(),
          amount: amount,
          category: _category,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          spentAt: _spentAt,
          imagePath: kIsWeb ? null : _image?.path,
          imageBytes: kIsWeb ? _imageBytes : null,
          imageFileName: _image?.name,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm chi tiêu')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            _PhotoPicker(
              image: _image,
              imageBytes: _imageBytes,
              onTap: _showImageSource,
            ),
            const SizedBox(height: 18),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    controller: _titleController,
                    label: 'Tên khoản chi',
                    hint: 'Bún bò, cà phê, vé xe...',
                    prefixIcon: const Icon(Icons.edit_note_rounded),
                    validator: (value) =>
                        Validators.requiredText(value, 'Nhập tên khoản chi.'),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _amountController,
                    label: 'Số tiền',
                    hint: '35k, 1.5tr, 35000',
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
              label: 'Lưu chi tiêu',
              loading: _saving,
              icon: Icons.cloud_upload_rounded,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  final XFile? image;
  final Uint8List? imageBytes;
  final VoidCallback onTap;

  const _PhotoPicker({
    required this.image,
    required this.imageBytes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: Container(
        height: 250,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(32),
        ),
        child: image == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 42),
                  SizedBox(height: 12),
                  Text(
                    'Chụp hoặc chọn ảnh khoản chi',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Ảnh giúp bạn nhớ khoảnh khắc chi tiêu rõ hơn',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              )
            : _PickedImagePreview(image: image!, imageBytes: imageBytes),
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
