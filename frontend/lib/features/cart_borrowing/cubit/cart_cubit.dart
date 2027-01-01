import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/auth/repository/auth_storage.dart';
import 'package:frontend/features/books/models/book_model.dart'; // تأكدي من مسار book_model.dart عندكِ

import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartService _cartService;
  final AuthStorage _authStorage;

  CartCubit({
    required CartService cartService,
    required AuthStorage authStorage,
  }) : _cartService = cartService,
       _authStorage = authStorage,
       super(const CartState());

  /// بترجّع true إذا انضاف الكتاب أو زادت كميته، و false إذا نفدت الكمية المتوفرة
  bool addToCart(BookModel book, {int? returnDate}) {
    if (book.stockQuantity <= 0) return false;

    final currentItems = List<CartItemModel>.from(state.items);
    final index = currentItems.indexWhere((item) => item.book.id == book.id);

    if (index != -1) {
      final existing = currentItems[index];
      if (existing.quantity >= book.stockQuantity) {
        return false; // وصل للحد الأقصى المتوفر بالمخزون
      }
      currentItems[index] = existing.copyWith(
        quantity: existing.quantity + 1,
        returnDate: returnDate ?? existing.returnDate,
      );
    } else {
      currentItems.add(
        CartItemModel(book: book, quantity: 1, returnDate: returnDate),
      );
    }

    emit(
      state.copyWith(
        items: currentItems,
        status: CartStatus.initial,
        clearError: true,
      ),
    );
    return true;
  }

  void incrementQuantity(int bookId) {
    final currentItems = List<CartItemModel>.from(state.items);
    final index = currentItems.indexWhere((item) => item.book.id == bookId);
    if (index == -1) return;

    final item = currentItems[index];
    if (item.quantity >= item.book.stockQuantity) return;

    currentItems[index] = item.copyWith(quantity: item.quantity + 1);
    emit(
      state.copyWith(
        items: currentItems,
        status: CartStatus.initial,
        clearError: true,
      ),
    );
  }

  void decrementQuantity(int bookId) {
    final currentItems = List<CartItemModel>.from(state.items);
    final index = currentItems.indexWhere((item) => item.book.id == bookId);
    if (index == -1) return;

    final item = currentItems[index];
    if (item.quantity > 1) {
      currentItems[index] = item.copyWith(quantity: item.quantity - 1);
    } else {
      currentItems.removeAt(index);
    }

    emit(
      state.copyWith(
        items: currentItems,
        status: CartStatus.initial,
        clearError: true,
      ),
    );
  }

  void removeFromCart(int bookId) {
    final updated = state.items
        .where((item) => item.book.id != bookId)
        .toList();
    emit(
      state.copyWith(
        items: updated,
        status: CartStatus.initial,
        clearError: true,
      ),
    );
  }

  void setReturnDateForAll(int? returnDate) {
    final updated = state.items
        .map(
          (item) => item.copyWith(
            returnDate: returnDate,
            clearReturnDate: returnDate == null,
          ),
        )
        .toList();
    emit(
      state.copyWith(
        items: updated,
        status: CartStatus.initial,
        clearError: true,
      ),
    );
  }

  void clearCart() {
    emit(const CartState());
  }

  void resetStatus() {
    emit(state.copyWith(status: CartStatus.initial, clearError: true));
  }

  Future<void> submitOrder({
    String? deliveryLocation,
    String? paymentDetails,
  }) async {
    if (state.items.isEmpty || state.status == CartStatus.submitting) return;

    emit(
      state.copyWith(
        status: CartStatus.submitting,
        clearError: true,
        clearLastOrderId: true,
      ),
    );

    try {
      final userId = await _authStorage.getUserId();
      if (userId == null) {
        emit(
          state.copyWith(
            status: CartStatus.error,
            errorMessage: 'cart.user_not_found',
          ),
        );
        return;
      }

      await _cartService.submitBorrowOrder(
        userId: userId,
        items: state.items,
        deliveryLocation: deliveryLocation,
        paymentDetails: paymentDetails,
      );

      // ما بنفضّي السلة إلا بعد نجاح السيرفر
      emit(CartState(items: const [], status: CartStatus.success));
    } on DioException catch (e) {
      debugPrint(
        'Submit Order Error: ${e.type} ${e.response?.statusCode} ${e.response?.data}',
      );
      emit(
        state.copyWith(
          status: CartStatus.error,
          errorMessage: _orderErrorKey(e),
        ),
      );
    } catch (e, s) {
      debugPrint('Submit Order Error: $e\n$s');
      emit(
        state.copyWith(
          status: CartStatus.error,
          errorMessage: 'cart.order_error',
        ),
      );
    }
  }

  String _orderErrorKey(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'cart.timeout';
      case DioExceptionType.connectionError:
        return 'cart.no_internet';
      default:
        break;
    }

    final status = e.response?.statusCode ?? 0;
    final data = e.response?.data;
    final serverMsg = data is Map ? data['message']?.toString() : null;

    if (status == 422 &&
        serverMsg != null &&
        serverMsg.toLowerCase().contains('insufficient stock')) {
      return 'cart.insufficient_stock';
    }
    if (status == 422) return 'cart.validation_error';
    if (status >= 500) return 'cart.server_error';
    return 'cart.order_error';
  }
}
