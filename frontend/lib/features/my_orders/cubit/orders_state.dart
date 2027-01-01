import '../models/order_model.dart';

abstract class OrdersState {
  const OrdersState();
}

class OrdersInitial extends OrdersState {
  const OrdersInitial();
}

class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

class OrdersSuccess extends OrdersState {
  final List<OrderModel> orders;

  const OrdersSuccess(this.orders);
}

class OrdersError extends OrdersState {
  final String message;

  const OrdersError(this.message);
}
