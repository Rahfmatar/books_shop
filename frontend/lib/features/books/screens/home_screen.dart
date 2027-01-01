import 'dart:async';

import 'package:frontend/features/cart_borrowing/widgets/cart_header_button.dart';
import 'package:frontend/features/cart_borrowing/widgets/add_to_cart_icon_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/books/cubit/home_cubit.dart';
import 'package:frontend/features/books/cubit/home_state.dart';
import 'package:frontend/features/books/screens/book_details_screen.dart';
import 'package:frontend/features/books/widgets/favorite_button.dart';
import 'package:frontend/features/notifications/pages/notification_page.dart';
import 'package:frontend/features/profile/cubit/profile_cubit.dart';
import 'package:frontend/features/profile/cubit/profile_state.dart';

import '../../../core/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: const [
              _HomeHeader(),
              _WelcomeSection(),
              SizedBox(height: 5),
              _SearchSection(),
              _CategoriesSection(),
              _BooksSection(),
            ],
          ),
        ),
      ),
    );
  }
}

// Header الخاص بالصفحة الرئيسية
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 1),
        ),
      ),
      child: Row(
        children: [
          // شعار التطبيق
          CircleAvatar(
            radius: 22,
            backgroundColor: Theme.of(context).cardColor,
            child: Icon(
              Icons.menu_book_rounded,
              color: AppColors.primary,
              size: 25,
            ),
          ),

          const SizedBox(width: 10),

          // معلومات التطبيق والجامعة
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BORA',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  context.tr('home.university'),
                  style: TextStyle(
                    color: Theme.of(context).hintColor,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          //زر السلة
          const CartHeaderButton(),
          // زر الإشعارات
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationPage(),
                ),
              );
            },
            icon: Icon(
              Icons.notifications_none_rounded,
              color: Theme.of(context).colorScheme.onSurface,
              size: 26,
            ),
          ),

          CircleAvatar(
            radius: 20,
            backgroundColor: Theme.of(context).primaryColor,
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                if (state is ProfileSuccess) {
                  return Text(
                    state.user.name.isNotEmpty
                        ? state.user.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }

                return const Icon(Icons.person, color: Colors.white);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  const _WelcomeSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // لتحديد اسم المستخدم وكتابته
          BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              if (state is ProfileSuccess) {
                return Text(
                  context.tr(
                    'home.welcome',
                    namedArgs: {'name': state.user.name},
                  ),
                  style: TextStyle(
                    //color: AppColors.textPrimary,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }

              return const SizedBox();
            },
          ),

          const SizedBox(height: 6),

          Text(
            context.tr('home.welcome_subtitle'),
            style: TextStyle(
              // color: AppColors.textSecondary,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchSection extends StatefulWidget {
  const _SearchSection();

  @override
  State<_SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends State<_SearchSection> {
  final TextEditingController searchController = TextEditingController();
  Timer? searchTimer;
  @override
  void dispose() {
    searchTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void searchBooks() {
    searchTimer?.cancel();

    searchTimer = Timer(const Duration(milliseconds: 500), () {
      final query = searchController.text.trim();

      context.read<HomeCubit>().search(title: query.isEmpty ? null : query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(
              height: 46,
              child: TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                onChanged: (_) => searchBooks(),
                decoration: InputDecoration(
                  hintText: context.tr('home.search_hint'),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    // color: AppColors.textSecondary,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey.shade400
                        : AppColors.textSecondary,
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 0,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          SizedBox(
            width: 46,
            height: 46,
            child: IconButton(
              onPressed: searchBooks,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.search_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsetsDirectional.only(
            top: 24,
            start: 20,
            end: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('home.categories'),
                style: TextStyle(
                  // color: AppColors.textPrimary,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.categories.length + 1,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    // أول عنصر هو خيار عرض جميع الكتب
                    final isAll = index == 0;

                    final category = isAll ? null : state.categories[index - 1];

                    final isSelected = isAll
                        ? state.selectedCategoryId == null
                        : state.selectedCategoryId == category!.id;

                    return GestureDetector(
                      onTap: () {
                        context.read<HomeCubit>().selectCategory(category?.id);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                // : Theme.of(context).cardColor,
                                : Theme.of(context).dividerColor,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          isAll ? context.tr('home.all') : category!.name,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                // : AppColors.textPrimary,
                                : Theme.of(context).textTheme.bodyLarge?.color,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BooksSection extends StatelessWidget {
  const _BooksSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state.status == HomeStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == HomeStatus.error) {
          return Center(child: Text(context.tr('home.load_error')));
        }

        if (state.books.isEmpty) {
          return Center(child: Text(context.tr('home.no_books')));
        }

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('home.books'),
                style: TextStyle(
                  // color: AppColors.textPrimary,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.books.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.65,
                ),
                itemBuilder: (context, index) {
                  final book = state.books[index];

                  return Card(
                    // color: AppColors.cardBackground,
                    color: Theme.of(context).cardColor,
                    surfaceTintColor: Colors.transparent,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    BookDetailsScreen(bookId: book.id),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    // color: AppColors.textPrimary,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  book.author,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    // color: AppColors.textSecondary,
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.grey.shade400
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${book.price} ${context.tr('home.currency')}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    // color: AppColors.primary,
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? const Color(0xFFD46237)
                                        : AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          child: FavoriteButton(bookId: book.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
