import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kalaah_mobile/features/home/data/home_providers.dart';
import 'package:kalaah_mobile/features/wishlist/data/wishlist_providers.dart';
import 'package:kalaah_mobile/shared/widgets/error_display.dart';
import 'package:kalaah_mobile/shared/widgets/product_card.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);
    final featuredAsync = ref.watch(featuredProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wishlist'),
      ),
      body: wishlistAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorDisplay(
          message: error.toString().replaceFirst('ApiException: ', ''),
          onRetry: () => ref.read(wishlistProvider.notifier).loadWishlist(),
        ),
        data: (wishlistIds) {
          if (wishlistIds.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'Your wishlist is empty',
              subtitle: 'Save your favourite items here',
              buttonLabel: 'Discover Products',
              onButtonPressed: () => context.push('/products'),
            );
          }

          // If products are loaded, show them filtered by wishlist
          return featuredAsync.when(
            data: (allProducts) {
              final wishlistedProducts = allProducts
                  .where((p) => wishlistIds.contains(p.id))
                  .toList();

              if (wishlistedProducts.isEmpty) {
                // Products IDs don't match featured - show IDs as placeholder
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: wishlistIds.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(Icons.favorite, color: Colors.red),
                      title: Text('Product ID: ${wishlistIds[index]}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => ref
                            .read(wishlistProvider.notifier)
                            .remove(wishlistIds[index]),
                      ),
                    );
                  },
                );
              }

              return RefreshIndicator(
                onRefresh: () =>
                    ref.read(wishlistProvider.notifier).loadWishlist(),
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.68,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: wishlistedProducts.length,
                  itemBuilder: (context, index) {
                    final product = wishlistedProducts[index];
                    return ProductCard(
                      product: product,
                      isWishlisted: true,
                      onTap: () =>
                          context.push('/product/${product.slug}'),
                      onWishlistToggle: () => ref
                          .read(wishlistProvider.notifier)
                          .toggle(product.id),
                    );
                  },
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wishlistIds.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.red),
                  title: Text('Product ID: ${wishlistIds[index]}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref
                        .read(wishlistProvider.notifier)
                        .remove(wishlistIds[index]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
