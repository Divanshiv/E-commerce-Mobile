import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/features/wishlist/data/wishlist_repository.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return WishlistRepository();
});

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, AsyncValue<List<String>>>((ref) {
  return WishlistNotifier(ref.read(wishlistRepositoryProvider));
});

final wishlistCountProvider = Provider<int>((ref) {
  final wishlistAsync = ref.watch(wishlistProvider);
  return wishlistAsync.whenOrNull(data: (list) => list.length) ?? 0;
});

final isWishlistedProvider =
    Provider.family<bool, String>((ref, String productId) {
  final wishlistAsync = ref.watch(wishlistProvider);
  return wishlistAsync.whenOrNull(
        data: (list) => list.contains(productId),
      ) ??
      false;
});

class WishlistNotifier extends StateNotifier<AsyncValue<List<String>>> {
  final WishlistRepository _repository;

  WishlistNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    try {
      final wishlist = await _repository.getWishlist();
      state = AsyncValue.data(wishlist);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggle(String productId) async {
    try {
      final isWishlisted = await _repository.toggleWishlist(productId);
      final current =
          state.whenOrNull(data: (list) => list) ?? [];
      if (isWishlisted) {
        state = AsyncValue.data([...current, productId]);
      } else {
        state = AsyncValue.data(
            current.where((id) => id != productId).toList());
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> remove(String productId) async {
    try {
      await _repository.removeFromWishlist(productId);
      final current =
          state.whenOrNull(data: (list) => list) ?? [];
      state = AsyncValue.data(
          current.where((id) => id != productId).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
