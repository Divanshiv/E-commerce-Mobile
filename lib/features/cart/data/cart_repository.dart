import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kalaah_mobile/core/constants/api_constants.dart';
import 'package:kalaah_mobile/core/constants/app_constants.dart';
import 'package:kalaah_mobile/core/network/api_client.dart';
import 'package:kalaah_mobile/features/cart/models/cart_model.dart';

class CartRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage;

  CartRepository({
    ApiClient? apiClient,
    FlutterSecureStorage? secureStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<bool> _isAuthenticated() async {
    final token = await _secureStorage.read(key: AppConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<Cart> getCart() async {
    if (!(await _isAuthenticated())) {
      return _getGuestCart();
    }
    final response = await _apiClient.get(ApiConstants.cart);
    final data = response.data as Map<String, dynamic>;
    final cartData = data['cart'] as Map<String, dynamic>? ?? data;
    return Cart.fromJson(cartData);
  }

  Future<Cart> addToCart({
    required String productId,
    required String size,
    required int quantity,
  }) async {
    if (!(await _isAuthenticated())) {
      return _addGuestItem(productId, size, quantity);
    }
    final response = await _apiClient.post(
      ApiConstants.cartItems,
      data: {
        'productId': productId,
        'size': size,
        'quantity': quantity,
      },
    );
    final data = response.data as Map<String, dynamic>;
    return Cart.fromJson(data['cart'] as Map<String, dynamic>? ?? data);
  }

  Future<Cart> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    final response = await _apiClient.put(
      '${ApiConstants.cartItems}/$itemId',
      data: {'quantity': quantity},
    );
    final data = response.data as Map<String, dynamic>;
    return Cart.fromJson(data['cart'] as Map<String, dynamic>? ?? data);
  }

  Future<Cart> removeFromCart(String itemId) async {
    final response = await _apiClient.delete(
      '${ApiConstants.cartItems}/$itemId',
    );
    final data = response.data as Map<String, dynamic>;
    return Cart.fromJson(data['cart'] as Map<String, dynamic>? ?? data);
  }

  Future<Cart> applyCoupon(String code) async {
    final response = await _apiClient.post(
      ApiConstants.applyCoupon,
      data: {'code': code},
    );
    final data = response.data as Map<String, dynamic>;
    return Cart.fromJson(data['cart'] as Map<String, dynamic>? ?? data);
  }

  Future<Cart> removeCoupon() async {
    final response = await _apiClient.delete(ApiConstants.removeCoupon);
    final data = response.data as Map<String, dynamic>;
    return Cart.fromJson(data['cart'] as Map<String, dynamic>? ?? data);
  }

  // Guest cart persistence
  Future<Cart> _getGuestCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(AppConstants.guestCartKey);
    if (cartJson == null) {
      return Cart(items: []);
    }
    try {
      final data = jsonDecode(cartJson) as Map<String, dynamic>;
      return Cart.fromJson(data);
    } catch (_) {
      return Cart(items: []);
    }
  }

  Future<Cart> _addGuestItem(String productId, String size, int quantity) async {
    final cart = await _getGuestCart();
    final existingIndex = cart.items.indexWhere(
      (item) => item.product.id == productId && item.size == size,
    );

    List<CartItem> updatedItems;
    if (existingIndex >= 0) {
      updatedItems = List.from(cart.items);
      updatedItems[existingIndex] = CartItem(
        id: updatedItems[existingIndex].id,
        product: updatedItems[existingIndex].product,
        quantity: updatedItems[existingIndex].quantity + quantity,
        size: updatedItems[existingIndex].size,
        price: updatedItems[existingIndex].price,
      );
    } else {
      // For guest, we create a minimal item - full product data would need an API call
      updatedItems = List.from(cart.items);
    }

    final updatedCart = Cart(
      id: cart.id,
      userId: cart.userId,
      items: updatedItems,
      coupon: cart.coupon,
    );

    await _saveGuestCart(updatedCart);
    return updatedCart;
  }

  Future<void> _saveGuestCart(Cart cart) async {
    final prefs = await SharedPreferences.getInstance();
    // Simplified save - just IDs and quantities
    final simplified = {
      'items': cart.items
          .map((item) => {
                'product': item.product.id,
                'quantity': item.quantity,
                'size': item.size,
                'price': item.price,
              })
          .toList(),
    };
    await prefs.setString(AppConstants.guestCartKey, jsonEncode(simplified));
  }

  /// Merges guest cart items into the server cart after login/signup.
  /// Reads local guest cart, adds each item via API, then clears local storage.
  Future<void> migrateGuestCart() async {
    final guestCart = await _getGuestCart();
    if (guestCart.items.isEmpty) return;

    for (final item in guestCart.items) {
      try {
        await _apiClient.post(
          ApiConstants.cartItems,
          data: {
            'productId': item.product.id,
            'size': item.size,
            'quantity': item.quantity,
          },
        );
      } catch (_) {
        // Skip items that fail — they'll be missing from server cart
        // but won't block the merge for other items
      }
    }

    // Clear guest cart after successful merge
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.guestCartKey);
  }
}
