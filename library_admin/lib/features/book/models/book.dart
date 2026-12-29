class Book {
  final int id;
  final int categoryId;
  final String category;
  final String title;
  final String author;
  final String description;
  final int quantity;
  final double price;

  Book.fromJson(Map data)
    : id = data['id'],
      categoryId = data['category_id'],
      category = data['category']?['name'] ?? '',
      title = data['title'],
      author = data['author'],
      description = data['description'] ?? '',
      quantity = data['stock_quantity'],
      price = double.parse(data['price'].toString());
}
