import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';

class FavoriteButton extends StatelessWidget {
  final int bookId;

  const FavoriteButton({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        final isFavorite = state.favorites.any((book) => book.id == bookId);

        return IconButton(
          onPressed: () {
            if (isFavorite) {
              context.read<FavoritesCubit>().removeFavorite(bookId);
            } else {
              context.read<FavoritesCubit>().addFavorite(bookId);
            }
          },
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : Colors.grey,
          ),
        );
      },
    );
  }
}
