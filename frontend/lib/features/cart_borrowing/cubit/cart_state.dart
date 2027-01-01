import '../models/cart_item_model.dart';

enum CartStatus { initial, submitting, success, error }

class CartState {
  final List<CartItemModel> items;
  final CartStatus status;
  final String? errorMessage; // مفتاح ترجمة
  final int? lastOrderId;

  const CartState({
    this.items = const [],
    this.status = CartStatus.initial,
    this.errorMessage,
    this.lastOrderId,
  });

  int get totalItemsCount => items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => items.fold(0.0, (sum, item) => sum + item.subtotal);

  bool containsBook(int bookId) => items.any((item) => item.book.id == bookId);

  CartState copyWith({
    List<CartItemModel>? items,
    CartStatus? status,
    String? errorMessage,
    bool clearError = false,
    int? lastOrderId,
    bool clearLastOrderId = false,
  }) {
    return CartState(
      items: items ?? this.items,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastOrderId: clearLastOrderId ? null : (lastOrderId ?? this.lastOrderId),
    );
  }
}
