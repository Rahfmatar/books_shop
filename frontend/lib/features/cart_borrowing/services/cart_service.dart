import 'package:dio/dio.dart';
import 'package:frontend/core/network/dio_client.dart';

import '../models/cart_item_model.dart';

class CartService {
  final Dio _dio = DioClient.getInstance();

  Future<void> submitBorrowOrder({
    required int userId,
    required List<CartItemModel> items,
    String? deliveryLocation,
    String? paymentDetails,
  }) async {
    Map<String, dynamic> body = {
      'user_id': userId,
      'items': items.map((item) => item.toOrderItemJson()).toList(),
    };

    if (deliveryLocation != null && deliveryLocation.trim().isNotEmpty) {
      body['delivery_location'] = deliveryLocation.trim();
    }
    if (paymentDetails != null && paymentDetails.trim().isNotEmpty) {
      body['payment_details'] = paymentDetails.trim();
    }

    await _dio.post('/orders', data: body);
  }
}
