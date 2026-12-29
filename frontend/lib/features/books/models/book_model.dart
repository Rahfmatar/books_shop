import 'category_model.dart';

class BookModel {
  final int id;
  final String title;
  final String author;
  final String? description;
  final double price;
  final int stockQuantity;
  final int? categoryId;
  final CategoryModel? category;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    this.description,
    required this.price,
    required this.stockQuantity,
    this.categoryId,
    this.category,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      description: json['description'],
      price: double.parse(json['price'].toString()),
      stockQuantity: int.parse(json['stock_quantity'].toString()),
      categoryId: json['category_id'] == null
          ? null
          : int.parse(json['category_id'].toString()),
      category: json['category'] == null
          ? null
          : CategoryModel.fromJson(Map<String, dynamic>.from(json['category'])),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'description': description,
      'price': price,
      'stock_quantity': stockQuantity,
      'category_id': categoryId,
      'category': category?.toJson(),
    };
  }
}
