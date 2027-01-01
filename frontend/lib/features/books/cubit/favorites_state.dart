import '../../books/models/book_model.dart';

enum FavoritesStatus { initial, loading, success, error }

class FavoritesState {
  final FavoritesStatus status;
  final List<BookModel> favorites;
  final String? errorMessage;

  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.favorites = const [],
    this.errorMessage,
  });

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<BookModel>? favorites,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FavoritesState(
      status: status ?? this.status,
      favorites: favorites ?? this.favorites,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
