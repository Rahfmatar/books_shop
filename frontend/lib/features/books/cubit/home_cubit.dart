import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/books_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final BooksRepository booksRepository;

  HomeCubit({required this.booksRepository}) : super(const HomeState());

  // تحميل الكتب والتصنيفات
  Future<void> loadHomeData() async {
    emit(state.copyWith(status: HomeStatus.loading));

    try {
      final results = await Future.wait([
        booksRepository.getBooks(),
        booksRepository.getCategories(),
      ]);

      emit(
        state.copyWith(
          status: HomeStatus.success,
          books: results[0] as dynamic,
          categories: results[1] as dynamic,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: HomeStatus.error, errorMessage: e.toString()),
      );
    }
  }

  // اختيار تصنيف
  Future<void> selectCategory(int? categoryId) async {
    emit(
      state.copyWith(
        status: HomeStatus.loading,
        selectedCategoryId: categoryId,
        clearCategory: categoryId == null,
      ),
    );

    try {
      final books = await booksRepository.getBooks(categoryId: categoryId);

      emit(
        state.copyWith(
          status: HomeStatus.success,
          books: books,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: HomeStatus.error, errorMessage: e.toString()),
      );
    }
  }

  // البحث عن الكتب
  Future<void> search({String? title, String? categoryName}) async {
    emit(state.copyWith(status: HomeStatus.loading));

    try {
      final books = await booksRepository.searchBooks(
        title: title,
        categoryName: categoryName,
      );

      emit(
        state.copyWith(
          status: HomeStatus.success,
          books: books,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: HomeStatus.error, errorMessage: e.toString()),
      );
    }
  }
}
