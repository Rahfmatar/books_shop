import 'package:flutter/material.dart';
import 'package:library_admin/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_admin/shared/cubits/catalog_cubit.dart';
import 'package:library_admin/features/book/models/book.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';
import 'package:library_admin/shared/widgets/admin_table.dart';
import 'package:library_admin/shared/widgets/catalog_dialog.dart';

class BookList extends StatelessWidget {
  final List<Book> books;
  final bool searching;
  const BookList({super.key, required this.books, this.searching = false});

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void showDetails(BuildContext context, Book book) {
    final request = context.read<CatalogCubit>().bookService.details(book.id);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.all(16),
        scrollable: true,
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.cardBackground,
              child: Icon(Icons.menu_book_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                book.title,
                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: FutureBuilder<Map>(
            future: request,
            builder: (_, snapshot) {
              if (snapshot.hasError) {
                final error = snapshot.error;
                return Text(error is ApiError ? error.message : 'تعذر تحميل التفاصيل');
              }
              final data = snapshot.data;
              if (data == null) return const Center(child: CircularProgressIndicator());
              final description = (data['description'] ?? '').toString().trim();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        detailRow('المؤلف', data['author'] ?? book.author),
                        detailRow('التصنيف', data['category'] ?? book.category),
                        detailRow('السعر', '${data['price'] ?? book.price.toStringAsFixed(2)}'),
                        detailRow('الكمية', '${data['quantity'] ?? book.quantity}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('الوصف', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(
                    description.isEmpty ? 'لا يوجد وصف' : description,
                    textDirection: RegExp(r'^[a-zA-Z]').hasMatch(description)
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  Widget actions(BuildContext context, Book book) {
    return PopupMenuButton<ActionType>(
      tooltip: 'خيارات ${book.title}',
      onSelected: (action) => showCatalogDialog(context, action, book),
      itemBuilder: (_) => const [
        PopupMenuItem(value: ActionType.editBook, child: Text('تعديل الكتاب')),
        PopupMenuItem(
          value: ActionType.deleteBook,
          child: Text('حذف الكتاب', style: TextStyle(color: AppColors.danger)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminTable<Book>(
      items: books,
      emptyText: searching ? 'لا توجد نتائج مطابقة' : 'لا توجد كتب حالياً',
      mobileRow: (book) => ListTile(
        onTap: () => showDetails(context, book),
        title: Text(
          book.title,
          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${book.author} • ${book.category}\nالسعر: ${book.price.toStringAsFixed(2)}     الكمية: ${book.quantity}',
        ),
        trailing: actions(context, book),
      ),
      columns: const [
        DataColumn(label: Text('الكتاب والمؤلف'), columnWidth: FlexColumnWidth(3)),
        DataColumn(label: Text('التصنيف'), columnWidth: FlexColumnWidth(1.6)),
        DataColumn(label: Text('السعر'), columnWidth: FlexColumnWidth()),
        DataColumn(label: Text('الكمية'), columnWidth: FlexColumnWidth()),
        DataColumn(label: Text('خيارات')),
      ],
      row: (book) => DataRow(
        cells: [
          DataCell(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
            onTap: () => showDetails(context, book),
          ),
          DataCell(Text(book.category, overflow: TextOverflow.ellipsis)),
          DataCell(Text(book.price.toStringAsFixed(2))),
          DataCell(
            Text(
              '${book.quantity}',
              style: TextStyle(
                color: book.quantity == 0 ? AppColors.danger : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataCell(actions(context, book)),
        ],
      ),
    );
  }
}
