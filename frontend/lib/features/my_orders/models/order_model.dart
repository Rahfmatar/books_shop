// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:collection/collection.dart';

import 'order_book_model.dart';

class OrderModel {
  final int id;
  final String status; // 'preparing', 'ready', 'delivered', 'cancelled'
  final String paymentStatus; // 'paid', 'unpaid'
  final String deliveryLocation;
  final String paymentDetails;
  final String createdAt;
  final List<OrderBookModel> books;
  OrderModel({
    required this.id,
    required this.status,
    required this.paymentStatus,
    required this.deliveryLocation,
    required this.paymentDetails,
    required this.createdAt,
    required this.books,
  });

  OrderModel copyWith({
    int? id,
    String? status,
    String? paymentStatus,
    String? deliveryLocation,
    String? paymentDetails,
    String? createdAt,
    List<OrderBookModel>? books,
  }) {
    return OrderModel(
      id: id ?? this.id,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      paymentDetails: paymentDetails ?? this.paymentDetails,
      createdAt: createdAt ?? this.createdAt,
      books: books ?? this.books,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'status': status,
      'paymentStatus': paymentStatus,
      'deliveryLocation': deliveryLocation,
      'paymentDetails': paymentDetails,
      'createdAt': createdAt,
      'books': books.map((x) => x.toMap()).toList(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as int,
      status: map['status'] as String,
      paymentStatus: map['paymentStatus'] as String,
      deliveryLocation: map['deliveryLocation'] as String,
      paymentDetails: map['paymentDetails'] as String,
      createdAt: map['createdAt'] as String,
      books: List<OrderBookModel>.from(
        (map['books'] as List<int>).map<OrderBookModel>(
          (x) => OrderBookModel.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderModel.fromJson(String source) =>
      OrderModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'OrderModel(id: $id, status: $status, paymentStatus: $paymentStatus, deliveryLocation: $deliveryLocation, paymentDetails: $paymentDetails, createdAt: $createdAt, books: $books)';
  }

  @override
  bool operator ==(covariant OrderModel other) {
    if (identical(this, other)) return true;
    final listEquals = const DeepCollectionEquality().equals;

    return other.id == id &&
        other.status == status &&
        other.paymentStatus == paymentStatus &&
        other.deliveryLocation == deliveryLocation &&
        other.paymentDetails == paymentDetails &&
        other.createdAt == createdAt &&
        listEquals(other.books, books);
  }

  @override
  int get hashCode {
    return id.hashCode ^
        status.hashCode ^
        paymentStatus.hashCode ^
        deliveryLocation.hashCode ^
        paymentDetails.hashCode ^
        createdAt.hashCode ^
        books.hashCode;
  }
}
