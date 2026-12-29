import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/books_repository.dart';
import 'book_details_state.dart';

class BookDetailsCubit extends Cubit<BookDetailsState> {
  final BooksRepository booksRepository;

  BookDetailsCubit({required this.booksRepository})
    : super(const BookDetailsState());

  Future<void> loadBookDetails(int id) async {
    if (isClosed) return;
    emit(
      const BookDetailsState(status: BookDetailsStatus.loading),
    ); //[span_2](start_span)[span_2](end_span)

    try {
      final book = await booksRepository.getBookDetails(id);
      if (isClosed) return;
      emit(BookDetailsState(status: BookDetailsStatus.success, book: book));
    } catch (e) {
      if (isClosed) return;
      emit(
        BookDetailsState(
          status: BookDetailsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
