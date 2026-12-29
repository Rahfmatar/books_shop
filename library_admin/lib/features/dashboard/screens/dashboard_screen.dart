import 'package:flutter/material.dart';
import 'package:library_admin/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_admin/shared/cubits/catalog_cubit.dart';
import 'package:library_admin/features/book/models/book.dart';
import 'package:library_admin/features/book/widgets/book_list.dart';
import 'package:library_admin/features/category/widgets/category_loader.dart';

class DashboardScreen extends StatelessWidget {
  final List<Book> books;
  final VoidCallback onBooks;

  const DashboardScreen({super.key, required this.books, required this.onBooks});

  Widget stat(String title, int value, IconData icon, [Color color = AppColors.primary]) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 22,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(title, style: const TextStyle(color: AppColors.textSecondary)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('$value', style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(icon, color: color),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...books]..sort((a, b) => a.quantity.compareTo(b.quantity));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (_, size) {
            final width = (size.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children:
                  [
                        stat('عناوين الكتب', books.length, Icons.menu_book_rounded),
                        stat(
                          'إجمالي النسخ',
                          books.fold<int>(0, (n, b) => n + b.quantity),
                          Icons.inventory_2_rounded,
                        ),
                        CategoryLoader(
                          catalog: context.read<CatalogCubit>(),
                          builder: (categories, _) =>
                              stat('تصنيفات الكتب', categories.length, Icons.category_rounded),
                        ),
                        stat(
                          'نفد المخزون',
                          books.where((b) => b.quantity == 0).length,
                          Icons.remove_shopping_cart_rounded,
                          AppColors.danger,
                        ),
                      ]
                      .map(
                        (item) => SizedBox(
                          width: size.maxWidth >= 760 ? (size.maxWidth - 36) / 4 : width,
                          child: item,
                        ),
                      )
                      .toList(),
            );
          },
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'الكتب الأقل توفراً',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(onPressed: onBooks, child: const Text('عرض كل الكتب')),
          ],
        ),
        const SizedBox(height: 8),
        BookList(books: sorted.take(5).toList()),
      ],
    );
  }
}
