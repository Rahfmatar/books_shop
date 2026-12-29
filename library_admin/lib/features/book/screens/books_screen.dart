import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_admin/shared/cubits/catalog_cubit.dart';
import 'package:library_admin/features/book/models/book.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';
import 'package:library_admin/features/book/widgets/book_list.dart';
import 'package:library_admin/shared/widgets/catalog_dialog.dart';
import 'package:library_admin/features/category/widgets/category_loader.dart';

class BooksScreen extends StatefulWidget {
  final List<Book> books;
  const BooksScreen({super.key, required this.books});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final title = TextEditingController();
  String category = '';
  List<Book>? results;
  String? error;
  bool busy = false;

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  void clear() {
    title.clear();
    setState(() {
      category = '';
      results = null;
      error = null;
    });
  }

  Future<void> search() async {
    if (busy) return;
    if (title.text.trim().isEmpty && category.isEmpty) {
      clear();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final books = await context.read<CatalogCubit>().bookService.books(
        title: title.text.trim(),
        category: category,
      );
      if (mounted) {
        setState(
          () => results = category.isEmpty
              ? books
              : books.where((book) => book.category == category).toList(),
        );
      }
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget titleField() {
    return TextField(
      controller: title,
      enabled: !busy,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => search(),
      decoration: const InputDecoration(
        labelText: 'عنوان الكتاب',
        prefixIcon: Icon(Icons.search_rounded, size: 20),
      ),
    );
  }

  Widget categoryFilter() {
    return CategoryLoader(
      catalog: context.read<CatalogCubit>(),
      builder: (names, _) => DropdownButtonFormField<String>(
        key: ValueKey(category),
        initialValue: category,
        isExpanded: true,
        menuMaxHeight: 320,
        borderRadius: BorderRadius.circular(10),
        decoration: const InputDecoration(
          labelText: 'التصنيف',
          prefixIcon: Icon(Icons.tune_rounded, size: 20),
        ),
        items: [
          const DropdownMenuItem(value: '', child: Text('كل التصنيفات')),
          for (final name in names.values.toSet())
            DropdownMenuItem(
              value: name,
              child: Text(name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: busy
            ? null
            : (value) {
                category = value ?? '';
                search();
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final books = results ?? widget.books;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                results == null ? 'كل الكتب (${books.length})' : 'نتائج البحث (${books.length})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
            ),
            FilledButton.icon(
              onPressed: () => showCatalogDialog(context, ActionType.addBook),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة كتاب'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (_, size) {
            final fieldWidth = size.maxWidth >= 600 ? (size.maxWidth - 186) / 2 : size.maxWidth;
            return Wrap(
              spacing: 10,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(width: fieldWidth, child: titleField()),
                SizedBox(width: fieldWidth, child: categoryFilter()),
                FilledButton(onPressed: busy ? null : search, child: const Text('بحث')),
                IconButton(
                  onPressed: busy ? null : clear,
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'مسح البحث',
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        if (busy)
          const LinearProgressIndicator()
        else if (error != null)
          Center(
            child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          )
        else
          BookList(books: books, searching: results != null),
      ],
    );
  }
}
