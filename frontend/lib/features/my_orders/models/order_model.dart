import 'order_book_model.dart';

class OrderModel {
  final int id;
  final String status;
  final String paymentStatus;
  final String? deliveryLocation;
  final String? paymentDetails;
  final String? createdAt;
  final List<OrderBookModel> books;

  const OrderModel({
    required this.id,
    required this.status,
    required this.paymentStatus,
    this.deliveryLocation,
    this.paymentDetails,
    this.createdAt,
    required this.books,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final rawItems = map['order_items'] ?? map['orderItems'];
    final itemsList = rawItems is List ? rawItems : const [];

    return OrderModel(
      id: int.tryParse(map['id']?.toString() ?? '') ?? 0,
      status: map['status']?.toString() ?? 'pending',
      paymentStatus: map['payment_status']?.toString() ?? 'unpaid',
      deliveryLocation: map['delivery_location']?.toString(),
      paymentDetails: map['payment_details']?.toString(),
      createdAt: map['created_at']?.toString(),
      books: itemsList
          .whereType()
          .map(
            (item) => OrderBookModel.fromMap(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }

  /// يعرض التاريخ بشكل مختصر مثل: 2026-12-18 بدل الطابع الزمني الطويل من السيرفر
  String get formattedDate {
    if (createdAt == null || createdAt!.isEmpty) return '';
    return createdAt!.split('T').first.split(' ').first;
  }
}
