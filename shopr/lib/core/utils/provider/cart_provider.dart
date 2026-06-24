import 'package:flutter_riverpod/legacy.dart';
import 'package:shopr/core/utils/models/cart_item_model.dart';
import 'package:shopr/core/utils/models/product_model.dart';

class CartNotifier
    extends StateNotifier<Map<int, CartItem>> {
  CartNotifier() : super({});

  void addToCart(Product product) {
    final item = state[product.id];

    if (item != null) {
      state = {
        ...state,
        product.id: item.copyWith(
          quantity: item.quantity + 1,
        ),
      };
    } else {
      state = {
        ...state,
        product.id: CartItem(
          product: product,
          quantity: 1,
        ),
      };
    }
  }

  void increment(int productId) {
    final item = state[productId];

    if (item == null) return;

    state = {
      ...state,
      productId: item.copyWith(
        quantity: item.quantity + 1,
      ),
    };
  }

  void decrement(int productId) {
    final item = state[productId];

    if (item == null) return;

    if (item.quantity == 1) {
      final updated = Map<int, CartItem>.from(state);
      updated.remove(productId);
      state = updated;
      return;
    }

    state = {
      ...state,
      productId: item.copyWith(
        quantity: item.quantity - 1,
      ),
    };
  }

  int getQuantity(int productId) {
    return state[productId]?.quantity ?? 0;
  }

  double get totalPrice {
    return state.values.fold(
      0,
      (sum, item) =>
          sum +
          (item.product.price * item.quantity),
    );
  }

  int get totalItems {
    return state.values.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }

  void removeFromCart(int productId) {
    final updated = Map<int, CartItem>.from(state);
    updated.remove(productId);
    state = updated;
  }

  void clearCart() {
    state = {};
  }
}

final cartProvider = StateNotifierProvider<
    CartNotifier,
    Map<int, CartItem>>(
  (ref) => CartNotifier(),
);