import '../models/book_model.dart';
import '../models/category_model.dart';

enum HomeStatus { initial, loading, success, error }

class HomeState {
  final HomeStatus status;
  final List<BookModel> books;
  final List<CategoryModel> categories;
  final int? selectedCategoryId;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.books = const [],
    this.categories = const [],
    this.selectedCategoryId,
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<BookModel>? books,
    List<CategoryModel>? categories,
    int? selectedCategoryId,
    String? errorMessage,
    bool clearCategory = false,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      books: books ?? this.books,
      categories: categories ?? this.categories,
      selectedCategoryId: clearCategory
          ? null
          : selectedCategoryId ?? this.selectedCategoryId,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
