// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class OrderBookModel {
  final int id;
  final String title;
  final String author;
  final double price;
  final String coverUrl; // رابط صورة الغلاف (مؤقتاً للـ UI)
  OrderBookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.coverUrl,
  });

  OrderBookModel copyWith({
    int? id,
    String? title,
    String? author,
    double? price,
    String? coverUrl,
  }) {
    return OrderBookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      price: price ?? this.price,
      coverUrl: coverUrl ?? this.coverUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'author': author,
      'price': price,
      'coverUrl': coverUrl,
    };
  }

  factory OrderBookModel.fromMap(Map<String, dynamic> map) {
    return OrderBookModel(
      id: map['id'] as int,
      title: map['title'] as String,
      author: map['author'] as String,
      price: map['price'] as double,
      coverUrl: map['coverUrl'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderBookModel.fromJson(String source) =>
      OrderBookModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'OrderBookModel(id: $id, title: $title, author: $author, price: $price, coverUrl: $coverUrl)';
  }

  @override
  bool operator ==(covariant OrderBookModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.author == author &&
        other.price == price &&
        other.coverUrl == coverUrl;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        author.hashCode ^
        price.hashCode ^
        coverUrl.hashCode;
  }
}
