import 'package:frontend/features/books/models/book_model.dart'; // تأكدي من مسار book_model.dart عندكِ

class CartItemModel {
  final BookModel book;
  final int quantity;
  final int? returnDate;

  const CartItemModel({required this.book, this.quantity = 1, this.returnDate});

  double get subtotal => book.price * quantity;

  CartItemModel copyWith({
    BookModel? book,
    int? quantity,
    int? returnDate,
    bool clearReturnDate = false,
  }) {
    return CartItemModel(
      book: book ?? this.book,
      quantity: quantity ?? this.quantity,
      returnDate: clearReturnDate ? null : (returnDate ?? this.returnDate),
    );
  }

  Map<String, dynamic> toOrderItemJson() {
    return {
      'book_id': book.id,
      'quantity': quantity,
      if (returnDate != null) 'return_date': returnDate,
    };
  }
}
