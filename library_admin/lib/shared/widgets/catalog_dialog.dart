import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_admin/shared/cubits/catalog_cubit.dart';
import 'package:library_admin/features/book/models/book.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';
import 'package:library_admin/features/category/widgets/category_loader.dart';

enum ActionType { addBook, editBook, deleteBook, addCategory }

Future<bool> showCatalogDialog(BuildContext context, ActionType action, [Book? book]) async {
  final catalog = context.read<CatalogCubit>();
  final saved = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _CatalogDialog(catalog: catalog, action: action, book: book),
  );
  if (saved != true || !context.mounted) return false;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(action == ActionType.deleteBook ? 'تم حذف الكتاب' : 'تم الحفظ بنجاح')),
    );
  if (action != ActionType.addCategory) await catalog.load();
  return true;
}

class _CatalogDialog extends StatefulWidget {
  final CatalogCubit catalog;
  final ActionType action;
  final Book? book;

  const _CatalogDialog({required this.catalog, required this.action, this.book});

  @override
  State<_CatalogDialog> createState() => _CatalogDialogState();
}

class _CatalogDialogState extends State<_CatalogDialog> {
  final form = GlobalKey<FormState>();
  final fields = <String, dynamic>{};
  bool busy = false;
  String? error;

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    form.currentState!.save();
    if ((widget.action == ActionType.addBook || widget.action == ActionType.editBook) &&
        fields['category_id'] == null) {
      setState(() => error = 'انتظر تحميل التصنيفات ثم اختر التصنيف');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      switch (widget.action) {
        case ActionType.addBook:
        case ActionType.editBook:
          await widget.catalog.bookService.saveBook(widget.book?.id, fields);
        case ActionType.deleteBook:
          await widget.catalog.bookService.deleteBook(widget.book!.id);
        case ActionType.addCategory:
          await widget.catalog.categoryService.addCategory(fields['name']);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = e.message;
      });
    }
  }

  Widget field(String key, String label, [String? value]) {
    final description = key == 'description';
    final price = key == 'price';
    final stock = key == 'stock_quantity';
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      keyboardType: price || stock ? TextInputType.numberWithOptions(decimal: price) : null,
      maxLines: description ? 3 : 1,
      validator: (input) {
        final text = input!.trim();
        if (description) return null;
        if (text.isEmpty) return 'الحقل مطلوب';
        if (price && !RegExp(r'^[0-9]{1,8}(\.[0-9]{1,2})?$').hasMatch(text)) return 'سعر غير صالح';
        if (stock) {
          final amount = int.tryParse(text, radix: 10);
          if (amount == null || amount < 0 || amount > 2147483647) return 'كمية غير صالحة';
        }
        if (text.length > 255) return 'الحد الأقصى 255 حرفاً';
        return null;
      },
      onSaved: (input) {
        final text = input!.trim();
        fields[key] = price || stock ? num.parse(text) : text;
      },
    );
  }

  Widget bookForm() {
    final book = widget.book;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        field('title', 'عنوان الكتاب', book?.title),
        field('author', 'المؤلف', book?.author),
        CategoryLoader(
          catalog: widget.catalog,
          builder: (categories, _) => DropdownButtonFormField<int>(
            isExpanded: true,
            borderRadius: BorderRadius.circular(10),
            initialValue: categories.containsKey(book?.categoryId) ? book?.categoryId : null,
            decoration: const InputDecoration(labelText: 'التصنيف'),
            items: [
              for (final item in categories.entries)
                DropdownMenuItem(
                  value: item.key,
                  child: Text(item.value, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (_) {},
            validator: (id) => categories.isEmpty
                ? 'لا توجد تصنيفات متاحة'
                : id == null
                ? 'اختر التصنيف'
                : null,
            onSaved: (id) => fields['category_id'] = id,
          ),
        ),
        Row(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: field('price', 'السعر', book?.price.toStringAsFixed(2))),
            Expanded(child: field('stock_quantity', 'الكمية', book?.quantity.toString())),
          ],
        ),
        field('description', 'الوصف (اختياري)', book?.description),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final deleting = widget.action == ActionType.deleteBook;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(16),
      title: Text(switch (widget.action) {
        ActionType.addBook => 'إضافة كتاب',
        ActionType.editBook => 'تعديل الكتاب',
        ActionType.deleteBook => 'حذف الكتاب',
        ActionType.addCategory => 'إضافة تصنيف',
      }),
      content: SizedBox(
        width: 420,
        child: Form(
          key: form,
          child: AbsorbPointer(
            absorbing: busy,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                if (deleting)
                  Text('هل تريد حذف «${widget.book!.title}»؟ لا يمكن التراجع عن الحذف.')
                else if (widget.action == ActionType.addCategory)
                  field('name', 'اسم التصنيف')
                else
                  bookForm(),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          style: deleting
              ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error)
              : null,
          onPressed: busy ? null : save,
          child: Text(
            busy
                ? 'جارٍ التنفيذ...'
                : deleting
                ? 'حذف'
                : 'حفظ',
          ),
        ),
      ],
    );
  }
}
