import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:library_admin/features/book/models/book.dart';
import 'package:library_admin/features/auth/services/auth_service.dart';
import 'package:library_admin/features/book/services/book_service.dart';
import 'package:library_admin/features/category/services/category_service.dart';

class CatalogState {
  final List<Book> books;
  final bool loading;
  final String? error;

  const CatalogState({this.books = const [], this.loading = false, this.error});
}

class CatalogCubit extends Cubit<CatalogState> {
  final BookService bookService;
  final CategoryService categoryService;

  CatalogCubit(AuthService api)
    : bookService = BookService(api),
      categoryService = CategoryService(api),
      super(const CatalogState());

  Future<void> load() async {
    if (isClosed || state.loading) return;
    emit(const CatalogState(loading: true));
    try {
      final books = await bookService.books();
      if (!isClosed) emit(CatalogState(books: books));
    } on ApiError catch (e) {
      if (!isClosed) emit(CatalogState(error: e.message));
    }
  }
}
