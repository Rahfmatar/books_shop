import 'package:dio/dio.dart';
import 'package:frontend/core/network/dio_client.dart';

import '../models/order_model.dart';

class OrdersService {
  final Dio _dio = DioClient.getInstance();

  Future<List<OrderModel>> getOrders(int userId) async {
    final response = await _dio.get(
      '/orders',
      queryParameters: {'user_id': userId},
    );

    final rawData = response.data['data'];
    if (rawData is! List) return [];

    return rawData
        .whereType()
        .map((item) => OrderModel.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<OrderModel> getOrderDetails(int orderId) async {
    final response = await _dio.get('/orders/$orderId');
    final orderData = response.data['data'];

    return OrderModel.fromMap(Map<String, dynamic>.from(orderData as Map));
  }
}
