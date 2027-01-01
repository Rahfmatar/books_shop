import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/books/models/book_model.dart'; // تأكدي من المسار
import 'package:frontend/features/cart_borrowing/cubit/cart_cubit.dart';

class AddToCartIconButton extends StatelessWidget {
  final BookModel book;

  const AddToCartIconButton({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final isOutOfStock = book.stockQuantity <= 0;

    // بيراقب بس إذا هاد الكتاب بالذات موجود بالسلة (ما بيعيد بناء باقي الكتب)
    final isInCart = context.select<CartCubit, bool>(
      (cubit) => cubit.state.containsBook(book.id),
    );

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        final added = context.read<CartCubit>().addToCart(book);
        final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();

        if (added) {
          messenger.showSnackBar(
            SnackBar(
              content: Text('cart.added_to_cart'.tr()),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          final errorKey = isOutOfStock
              ? 'cart.out_of_stock'
              : 'cart.stock_limit';
          messenger.showSnackBar(
            SnackBar(
              content: Text(errorKey.tr()),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          isInCart ? Icons.shopping_cart : Icons.add_shopping_cart_outlined,
          size: 22,
          color: isOutOfStock
              ? Colors.grey
              : (isInCart ? primaryColor : Colors.grey.shade600),
        ),
      ),
    );
  }
}
