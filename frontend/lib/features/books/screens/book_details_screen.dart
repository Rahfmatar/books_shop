import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/books/widgets/favorite_button.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/book_details_cubit.dart';
import '../cubit/book_details_state.dart';
import '../repository/books_repository.dart';

class BookDetailsScreen extends StatelessWidget {
  final int bookId;

  const BookDetailsScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider(
      create: (_) =>
          BookDetailsCubit(booksRepository: context.read<BooksRepository>())
            ..loadBookDetails(bookId),

      child: Scaffold(
        backgroundColor: Theme.of(context).cardColor,

        appBar: AppBar(
          title: Text(
            context.tr('book_details.title'),
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          //backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),

        body: BlocBuilder<BookDetailsCubit, BookDetailsState>(
          builder: (context, state) {
            if (state.status == BookDetailsStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == BookDetailsStatus.error) {
              return Center(child: Text(context.tr('book_details.load_error')));
            }

            if (state.status == BookDetailsStatus.success) {
              final book = state.book!;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // مساحة غلاف الكتاب
                    Container(
                      width: double.infinity,
                      height: 240,
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 65,
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // عنوان الكتاب
                    // عنوان الكتاب وزر المفضلة
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            book.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),

                        FavoriteButton(bookId: bookId),
                      ],
                    ),

                    const SizedBox(height: 10),
                    const SizedBox(height: 10),

                    // اسم المؤلف
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline,
                          color: AppColors.textSecondary,
                          size: 19,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            book.author,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // التصنيف
                    _InfoCard(
                      title: context.tr('book_details.category'),
                      value:
                          book.category ??
                          context.tr('book_details.no_category'),
                      icon: Icons.category_outlined,
                    ),

                    const SizedBox(height: 16),

                    // وصف الكتاب
                    Text(
                      context.tr('book_details.description'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      book.description ??
                          context.tr('book_details.no_description'),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.8,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // السعر والكمية
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            title: context.tr('book_details.price'),
                            value:
                                '${book.price} ${context.tr('home.currency')}',
                            icon: Icons.payments_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoCard(
                            title: context.tr('book_details.quantity'),
                            value: book.quantity.toString(),
                            icon: Icons.inventory_2_outlined,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // سأضيف عملية الاستعارة لاحقاً
                        },
                        icon: const Icon(Icons.menu_book_rounded),
                        label: Text(context.tr('book_details.borrow')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),

          const SizedBox(height: 10),

          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
