import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_admin/shared/cubits/catalog_cubit.dart';
import 'package:library_admin/shared/widgets/admin_table.dart';
import 'package:library_admin/shared/widgets/catalog_dialog.dart';
import 'package:library_admin/features/category/widgets/category_loader.dart';

class CategoriesScreen extends StatelessWidget {
  final CatalogState state;
  const CategoriesScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final counts = <int, int>{};
    for (final book in state.books) {
      counts[book.categoryId] = (counts[book.categoryId] ?? 0) + 1;
    }
    return CategoryLoader(
      catalog: context.read<CatalogCubit>(),
      builder: (categories, reload) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'التصنيفات (${categories.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ),
              FilledButton.icon(
                onPressed: () async {
                  final saved = await showCatalogDialog(context, ActionType.addCategory);
                  if (saved && context.mounted) reload();
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة تصنيف'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdminTable<MapEntry<int, String>>(
            items: categories.entries.toList(),
            emptyText: 'لا توجد تصنيفات متاحة',
            columns: const [
              DataColumn(label: Text('اسم التصنيف'), columnWidth: FlexColumnWidth(2)),
              DataColumn(label: Text('عدد الكتب'), columnWidth: FlexColumnWidth()),
            ],
            row: (item) => DataRow(
              cells: [
                DataCell(
                  Text(
                    item.value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(
                  Text(state.loading || state.error != null ? '—' : '${counts[item.key] ?? 0}'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
