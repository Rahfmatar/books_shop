import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/cart_borrowing/cubit/cart_cubit.dart';
import 'package:frontend/features/cart_borrowing/cubit/cart_state.dart';
import 'package:frontend/features/cart_borrowing/models/cart_item_model.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return BlocConsumer<CartCubit, CartState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == CartStatus.success) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('cart.borrow_success'.tr()),
                backgroundColor: Colors.green.shade700,
                behavior: SnackBarBehavior.floating,
              ),
            );
          context.read<CartCubit>().resetStatus();
        } else if (state.status == CartStatus.error) {
          final errorKey = state.errorMessage ?? 'cart.order_error';
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(errorKey.tr()),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
              ),
            );
          context.read<CartCubit>().resetStatus();
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == CartStatus.submitting;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'cart.title'.tr(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            centerTitle: true,
            elevation: 0,
          ),
          body: state.items.isEmpty
              ? _EmptyCartView(primaryColor: primaryColor, isDark: isDark)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return _CartItemCard(
                      item: item,
                      primaryColor: primaryColor,
                      isDark: isDark,
                      isSubmitting: isSubmitting,
                    );
                  },
                ),
          bottomNavigationBar: state.items.isEmpty
              ? null
              : _CartBottomBar(
                  state: state,
                  primaryColor: primaryColor,
                  isDark: isDark,
                  isSubmitting: isSubmitting,
                ),
        );
      },
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final Color primaryColor;
  final bool isDark;
  final bool isSubmitting;

  const _CartItemCard({
    required this.item,
    required this.primaryColor,
    required this.isDark,
    required this.isSubmitting,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final secondaryTextColor = isDark
        ? Colors.grey.shade400
        : const Color(0xFF6B5E53);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryColor.withOpacity(isDark ? 0.25 : 0.14),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // غلاف الكتاب (أيقونة مؤقتة لحين إضافة الصور بالباك)
          Container(
            width: 58,
            height: 76,
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(isDark ? 0.18 : 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.menu_book_rounded, color: primaryColor, size: 28),
          ),
          const SizedBox(width: 14),

          // تفاصيل الكتاب + عداد الكمية
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.book.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  item.book.author,
                  style: TextStyle(fontSize: 13.5, color: secondaryTextColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // شارة مدة الاستعارة (تظهر لما المستخدم يختار مدة)
                    if (item.returnDate != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(isDark ? 0.2 : 0.09),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${item.returnDate} ${'cart.days'.tr()}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ),

                    // أزرار التحكم بالكمية (- / +)
                    Container(
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: (!isSubmitting && item.quantity > 1)
                                ? () => context
                                      .read<CartCubit>()
                                      .decrementQuantity(item.book.id)
                                : null,
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.remove, size: 16),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '${item.quantity}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: textColor,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: isSubmitting
                                ? null
                                : () {
                                    if (item.quantity >=
                                        item.book.stockQuantity) {
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'cart.stock_limit'.tr(),
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      return;
                                    }
                                    context.read<CartCubit>().incrementQuantity(
                                      item.book.id,
                                    );
                                  },
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.add, size: 16),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // زر الحذف
          IconButton(
            onPressed: isSubmitting
                ? null
                : () => context.read<CartCubit>().removeFromCart(item.book.id),
            style: IconButton.styleFrom(
              backgroundColor: Colors.redAccent.withOpacity(
                isDark ? 0.16 : 0.08,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartBottomBar extends StatelessWidget {
  final CartState state;
  final Color primaryColor;
  final bool isDark;
  final bool isSubmitting;

  const _CartBottomBar({
    required this.state,
    required this.primaryColor,
    required this.isDark,
    required this.isSubmitting,
  });

  static const List<int> _durationOptions = [7, 14, 30];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final secondaryTextColor = isDark
        ? Colors.grey.shade400
        : const Color(0xFF6B5E53);
    final selectedDays = state.items.isNotEmpty
        ? state.items.first.returnDate
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // اختيار مدة الاستعارة (اختياري)
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: secondaryTextColor,
                ),
                const SizedBox(width: 6),
                Text(
                  'cart.borrow_duration'.tr(),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _durationOptions.map((days) {
                final isSelected = selectedDays == days;
                return ChoiceChip(
                  label: Text('$days ${'cart.days'.tr()}'),
                  selected: isSelected,
                  selectedColor: primaryColor.withOpacity(isDark ? 0.3 : 0.16),
                  backgroundColor: theme.scaffoldBackgroundColor,
                  labelStyle: TextStyle(
                    color: isSelected ? primaryColor : textColor,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: isSelected ? primaryColor : theme.dividerColor,
                  ),
                  onSelected: isSubmitting
                      ? null
                      : (_) {
                          context.read<CartCubit>().setReturnDateForAll(
                            isSelected ? null : days,
                          );
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Divider(color: theme.dividerColor, height: 1),
            const SizedBox(height: 12),

            // إجمالي الكتب
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'cart.total_books'.tr(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(isDark ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.totalItemsCount}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // زر إرسال الطلبية
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () => context.read<CartCubit>().submitOrder(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: primaryColor.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'cart.submit_request'.tr(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCartView extends StatelessWidget {
  final Color primaryColor;
  final bool isDark;

  const _EmptyCartView({required this.primaryColor, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final secondaryTextColor = isDark
        ? Colors.grey.shade400
        : const Color(0xFF6B5E53);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // حلقتين متداخلتين تعطي عمق حلو بدل الصورة لحين تجهيز رسمة/أيقونة مخصصة
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(isDark ? 0.1 : 0.06),
                shape: BoxShape.circle,
              ),
              child: Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(isDark ? 0.18 : 0.11),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: primaryColor.withOpacity(isDark ? 0.35 : 0.2),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.shopping_bag_outlined,
                  size: 62,
                  color: primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'cart.empty_title'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'cart.empty_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.5,
                color: secondaryTextColor,
              ),
            ),
            if (Navigator.canPop(context)) ...[
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.menu_book_rounded, size: 20),
                label: Text(
                  'cart.browse_books'.tr(),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
