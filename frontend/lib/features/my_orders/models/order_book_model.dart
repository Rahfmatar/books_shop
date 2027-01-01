class OrderBookModel {
  final int id;
  final String title;
  final String author;
  final double price;
  final int quantity;
  final int? returnDate;

  const OrderBookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.quantity,
    this.returnDate,
  });

  factory OrderBookModel.fromMap(Map<String, dynamic> map) {
    final rawBook = map['book'];
    final bookData = rawBook is Map
        ? Map<String, dynamic>.from(rawBook)
        : <String, dynamic>{};

    return OrderBookModel(
      id:
          int.tryParse((bookData['id'] ?? map['book_id'])?.toString() ?? '') ??
          0,
      title: bookData['title']?.toString() ?? '',
      author: bookData['author']?.toString() ?? '',
      price: double.tryParse(bookData['price']?.toString() ?? '') ?? 0.0,
      quantity: int.tryParse(map['quantity']?.toString() ?? '') ?? 1,
      returnDate: int.tryParse(map['return_date']?.toString() ?? ''),
    );
  }
}
