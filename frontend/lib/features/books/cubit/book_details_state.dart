import '../models/book_details_model.dart';

enum BookDetailsStatus { initial, loading, success, error }

class BookDetailsState {
  final BookDetailsStatus status;
  final BookDetailsModel? book;
  final String? errorMessage;

  const BookDetailsState({
    this.status = BookDetailsStatus.initial,
    this.book,
    this.errorMessage,
  });
}
