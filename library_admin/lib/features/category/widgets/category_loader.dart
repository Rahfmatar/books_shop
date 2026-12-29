import 'package:flutter/material.dart';
import 'package:library_admin/core/theme/app_colors.dart';

import 'package:library_admin/shared/cubits/catalog_cubit.dart';

class CategoryLoader extends StatefulWidget {
  final CatalogCubit catalog;
  final Widget Function(Map<int, String> categories, VoidCallback reload) builder;
  const CategoryLoader({super.key, required this.catalog, required this.builder});

  @override
  State<CategoryLoader> createState() => _CategoryLoaderState();
}

class _CategoryLoaderState extends State<CategoryLoader> {
  late Future<Map<int, String>> categories = widget.catalog.categoryService.categories();

  void reload() {
    setState(() {
      categories = widget.catalog.categoryService.categories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<int, String>>(
      future: categories,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(
            child: Text('حدث خطأ', style: TextStyle(color: AppColors.danger)),
          );
        }
        return widget.builder(snapshot.data!, reload);
      },
    );
  }
}
