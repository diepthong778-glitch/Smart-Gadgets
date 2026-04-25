import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/expense_db.dart';
import '../models/expense.dart';
import '../utils/money.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final _picker = ImagePicker();

  XFile? _pickedImage;
  DateTime _selectedDate = DateTime.now();
  String _category = 'Ăn uống';
  bool _saving = false;

  final List<String> _categories = [
    'Ăn uống',
    'Di chuyển',
    'Mua sắm',
    'Giải trí',
    'Học tập',
    'Khác',
  ];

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
      imageQuality: 80,
      maxWidth: 1600,
    );

    if (image == null) return;

    setState(() {
      _pickedImage = image;
    });
  }

  Future<String?> _copyImageToAppFolder(XFile image) async {
    final appDir = await getApplicationDocumentsDirectory();
    final imageDir = Directory(p.join(appDir.path, 'expense_photos'));

    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }

    final ext = p.extension(image.path).isEmpty ? '.jpg' : p.extension(image.path);
    final fileName = 'expense_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedPath = p.join(imageDir.path, fileName);

    final savedFile = await File(image.path).copy(savedPath);
    return savedFile.path;
  }

  Future<void> _saveExpense() async {
    final title = _titleController.text.trim();
    final amount = parseVndInput(_amountController.text);

    if (title.isEmpty) {
      _showMessage('Vui lòng nhập tên món hoặc tên sản phẩm.');
      return;
    }

    if (amount <= 0) {
      _showMessage('Vui lòng nhập số tiền hợp lệ.');
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      String? imagePath;

      if (_pickedImage != null) {
        imagePath = await _copyImageToAppFolder(_pickedImage!);
      }

      final expense = Expense(
        title: title,
        amount: amount,
        category: _category,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        imagePath: imagePath,
        spentAt: _selectedDate,
        createdAt: DateTime.now(),
      );

      await ExpenseDb.instance.insertExpense(expense);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showMessage('Lưu thất bại: $e');
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );

    if (date == null) return;

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        DateTime.now().hour,
        DateTime.now().minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final preview = _pickedImage == null ? null : File(_pickedImage!.path);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm chi tiêu'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onTap: () => _pickImage(ImageSource.camera),
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.black12),
              ),
              child: preview == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_rounded, size: 48),
                        SizedBox(height: 12),
                        Text('Chụp ảnh món ăn / món đã mua'),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.file(
                        preview,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_rounded),
                  label: const Text('Thư viện'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Tên món / sản phẩm',
              hintText: 'Ví dụ: Bún bò, trà sữa, xăng xe',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Số tiền',
              hintText: 'Ví dụ: 35k hoặc 35000',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(
              labelText: 'Loại chi tiêu',
              border: OutlineInputBorder(),
            ),
            items: _categories.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(category),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _category = value;
              });
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Ghi chú',
              hintText: 'Ví dụ: Ăn trưa gần trường',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_month_rounded),
            title: const Text('Ngày chi tiêu'),
            subtitle: Text(
              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
            ),
            trailing: TextButton(
              onPressed: _pickDate,
              child: const Text('Đổi ngày'),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _saveExpense,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
            ),
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Lưu chi tiêu'),
          ),
        ],
      ),
    );
  }
}