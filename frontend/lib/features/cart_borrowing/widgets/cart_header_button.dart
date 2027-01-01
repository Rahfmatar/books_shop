import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/cart_borrowing/cubit/cart_cubit.dart';
import 'package:frontend/features/cart_borrowing/cubit/cart_state.dart';
import 'package:frontend/features/cart_borrowing/pages/cart_page.dart';

class CartHeaderButton extends StatelessWidget {
  const CartHeaderButton({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (previous, current) =>
          previous.totalItemsCount != current.totalItemsCount,
      builder: (context, state) {
        final count = state.totalItemsCount;

        return IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
          },
          icon: Badge(
            isLabelVisible: count > 0,
            backgroundColor: primaryColor,
            label: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: const Icon(Icons.shopping_cart_outlined),
          ),
        );
      },
    );
  }
}
