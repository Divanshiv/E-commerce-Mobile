import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/features/cart/data/cart_repository.dart';
import 'package:kalaah_mobile/features/cart/models/cart_model.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository();
});

final cartProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<Cart>>((ref) {
  return CartNotifier(ref.read(cartRepositoryProvider));
});

final cartItemCountProvider = Provider<int>((ref) {
  final cartAsync = ref.watch(cartProvider);
  return cartAsync.whenOrNull(data: (cart) => cart.itemCount) ?? 0;
});

final cartSubtotalProvider = Provider<double>((ref) {
  final cartAsync = ref.watch(cartProvider);
  return cartAsync.whenOrNull(data: (cart) => cart.subtotal) ?? 0;
});

final cartTotalProvider = Provider<double>((ref) {
  final cartAsync = ref.watch(cartProvider);
  return cartAsync.whenOrNull(data: (cart) => cart.total) ?? 0;
});

class CartNotifier extends StateNotifier<AsyncValue<Cart>> {
  final CartRepository _repository;

  CartNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadCart();
  }

  Future<void> loadCart() async {
    state = const AsyncValue.loading();
    try {
      final cart = await _repository.getCart();
      state = AsyncValue.data(cart);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addItem({
    required String productId,
    required String size,
    required int quantity,
  }) async {
    try {
      final cart = await _repository.addToCart(
        productId: productId,
        size: size,
        quantity: quantity,
      );
      state = AsyncValue.data(cart);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateItemQuantity({
    required String itemId,
    required int quantity,
  }) async {
    try {
      Cart cart;
      if (quantity <= 0) {
        cart = await _repository.removeFromCart(itemId);
      } else {
        cart = await _repository.updateCartItem(
          itemId: itemId,
          quantity: quantity,
        );
      }
      state = AsyncValue.data(cart);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeItem(String itemId) async {
    try {
      final cart = await _repository.removeFromCart(itemId);
      state = AsyncValue.data(cart);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> applyCoupon(String code) async {
    try {
      final cart = await _repository.applyCoupon(code);
      state = AsyncValue.data(cart);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> removeCoupon() async {
    try {
      final cart = await _repository.removeCoupon();
      state = AsyncValue.data(cart);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clearCart() {
    state = AsyncValue.data(Cart(items: []));
  }
}
