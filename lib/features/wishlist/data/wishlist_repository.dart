import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kalaah_mobile/core/constants/api_constants.dart';
import 'package:kalaah_mobile/core/constants/app_constants.dart';
import 'package:kalaah_mobile/core/network/api_client.dart';

class WishlistRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage;

  WishlistRepository({
    ApiClient? apiClient,
    FlutterSecureStorage? secureStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<bool> _isAuthenticated() async {
    final token = await _secureStorage.read(key: AppConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<List<String>> getWishlist() async {
    if (!(await _isAuthenticated())) {
      return _getGuestWishlist();
    }
    final response = await _apiClient.get(ApiConstants.wishlist);
    final data = response.data as Map<String, dynamic>;
    final wishlistData = data['wishlist'] as Map<String, dynamic>? ?? data;
    final products = wishlistData['products'] as List? ?? [];
    return products.map((e) => e.toString()).toList();
  }

  Future<bool> toggleWishlist(String productId) async {
    if (!(await _isAuthenticated())) {
      return _toggleGuestWishlist(productId);
    }
    final response = await _apiClient.post(
      '${ApiConstants.wishlist}/$productId',
    );
    final data = response.data as Map<String, dynamic>;
    return data['isWishlisted'] ?? data['wishlisted'] ?? false;
  }

  Future<void> removeFromWishlist(String productId) async {
    if (!(await _isAuthenticated())) {
      await _removeGuestWishlist(productId);
      return;
    }
    await _apiClient.delete('${ApiConstants.wishlist}/$productId');
  }

  // Guest wishlist using SharedPreferences
  Future<List<String>> _getGuestWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final wishlistJson = prefs.getString(AppConstants.guestWishlistKey);
    if (wishlistJson == null) return [];
    try {
      final list = jsonDecode(wishlistJson) as List;
      return list.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> _toggleGuestWishlist(String productId) async {
    final wishlist = await _getGuestWishlist();
    if (wishlist.contains(productId)) {
      wishlist.remove(productId);
      await _saveGuestWishlist(wishlist);
      return false;
    } else {
      wishlist.add(productId);
      await _saveGuestWishlist(wishlist);
      return true;
    }
  }

  Future<void> _removeGuestWishlist(String productId) async {
    final wishlist = await _getGuestWishlist();
    wishlist.remove(productId);
    await _saveGuestWishlist(wishlist);
  }

  Future<void> _saveGuestWishlist(List<String> wishlist) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.guestWishlistKey, jsonEncode(wishlist));
  }
}
