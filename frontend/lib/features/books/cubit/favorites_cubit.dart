import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/books/repository/favorites_repository.dart';

import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesRepository favoritesRepository;

  FavoritesCubit({required this.favoritesRepository})
    : super(const FavoritesState());

  Future<void> loadFavorites() async {
    emit(state.copyWith(status: FavoritesStatus.loading));

    try {
      final favorites = await favoritesRepository.getFavorites();

      emit(
        state.copyWith(
          status: FavoritesStatus.success,
          favorites: favorites,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: FavoritesStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> addFavorite(int bookId) async {
    try {
      await favoritesRepository.addFavorite(bookId);

      await loadFavorites();
    } catch (e) {
      emit(
        state.copyWith(
          status: FavoritesStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> removeFavorite(int bookId) async {
    try {
      await favoritesRepository.removeFavorite(bookId);

      await loadFavorites();
    } catch (e) {
      emit(
        state.copyWith(
          status: FavoritesStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
