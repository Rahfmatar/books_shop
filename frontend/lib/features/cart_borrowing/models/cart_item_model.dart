// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class CartItemModel {
  final String id;
  final String title;
  final String auther;
  final int borrowDays;
  CartItemModel({
    required this.id,
    required this.title,
    required this.auther,
    required this.borrowDays,
  });

  CartItemModel copyWith({
    String? id,
    String? title,
    String? auther,
    int? borrowDays,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      auther: auther ?? this.auther,
      borrowDays: borrowDays ?? this.borrowDays,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'auther': auther,
      'borrowDays': borrowDays,
    };
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'] as String,
      title: map['title'] as String,
      auther: map['auther'] as String,
      borrowDays: map['borrowDays'] as int,
    );
  }

  String toJson() => json.encode(toMap());

  factory CartItemModel.fromJson(String source) =>
      CartItemModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'CartItemModel(id: $id, title: $title, auther: $auther, borrowDays: $borrowDays)';
  }

  @override
  bool operator ==(covariant CartItemModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.auther == auther &&
        other.borrowDays == borrowDays;
  }

  @override
  int get hashCode {
    return id.hashCode ^ title.hashCode ^ auther.hashCode ^ borrowDays.hashCode;
  }
}
