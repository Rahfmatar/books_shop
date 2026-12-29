class BookDetailsModel {
  final String title;
  final String? category;
  final String? description;
  final String author;
  final double price;
  final int quantity;

  const BookDetailsModel({
    required this.title,
    this.category,
    this.description,
    required this.author,
    required this.price,
    required this.quantity,
  });

  factory BookDetailsModel.fromJson(Map<String, dynamic> json) {
    return BookDetailsModel(
      title: json['title'] ?? '',
      category: json['category']?.toString(),
      description: json['description']?.toString(),
      author: json['author'] ?? '',
      price: double.parse(json['price'].toString()),
      quantity: int.parse(json['quantity'].toString()),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'description': description,
      'author': author,
      'price': price,
      'quantity': quantity,
    };
  }
}
