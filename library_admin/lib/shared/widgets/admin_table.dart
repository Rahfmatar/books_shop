import 'package:flutter/material.dart';
import 'package:library_admin/core/theme/app_colors.dart';

class AdminTable<T> extends StatelessWidget {
  final List<T> items;
  final List<DataColumn> columns;
  final DataRow Function(T) row;
  final Widget Function(T)? mobileRow;
  final String emptyText;

  const AdminTable({
    super.key,
    required this.items,
    required this.columns,
    required this.row,
    this.mobileRow,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Center(child: Text(emptyText)),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (_, size) {
          if (size.maxWidth < 680 && mobileRow != null) {
            return Column(
              children: ListTile.divideTiles(
                context: context,
                tiles: items.map(mobileRow!),
              ).toList(),
            );
          }
          return DataTable(
            horizontalMargin: 20,
            columnSpacing: 16,
            headingRowHeight: 48,
            headingTextStyle: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.bold),
            dataTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 15),
            headingRowColor: WidgetStatePropertyAll(AppColors.border.withValues(alpha: 0.5)),
            dataRowMinHeight: 68,
            dataRowMaxHeight: 68,
            columns: columns,
            rows: items.map(row).toList(),
          );
        },
      ),
    );
  }
}
