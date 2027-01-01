import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:frontend/features/my_orders/services/order_service.dart';

import 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final OrdersService _ordersService;
  final AuthStorage _authStorage;

  OrdersCubit({
    required OrdersService ordersService,
    required AuthStorage authStorage,
  }) : _ordersService = ordersService,
       _authStorage = authStorage,
       super(const OrdersInitial());

  Future<void> getMyOrders() async {
    emit(const OrdersLoading());

    try {
      final userId = await _authStorage.getUserId();
      if (isClosed) return;

      if (userId == null) {
        emit(const OrdersError('orders.user_not_found'));
        return;
      }

      final orders = await _ordersService.getOrders(userId);
      if (isClosed) return;

      emit(OrdersSuccess(orders));
    } on DioException catch (e) {
      debugPrint(
        'Get Orders Error: ${e.type} ${e.response?.statusCode} ${e.response?.data}',
      );
      if (isClosed) return;
      emit(OrdersError(_ordersErrorKey(e)));
    } catch (e, s) {
      debugPrint('Get Orders Error: $e\n$s');
      if (isClosed) return;
      emit(const OrdersError('orders.load_error'));
    }
  }

  String _ordersErrorKey(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'orders.timeout';
      case DioExceptionType.connectionError:
        return 'orders.no_internet';
      default:
        break;
    }

    final status = e.response?.statusCode ?? 0;
    if (status == 401) return 'orders.unauthorized';
    if (status >= 500) return 'orders.server_error';
    return 'orders.load_error';
  }
}
