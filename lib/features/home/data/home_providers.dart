import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/features/home/data/home_repository.dart';
import 'package:kalaah_mobile/features/home/models/brand_model.dart';
import 'package:kalaah_mobile/features/home/models/category_model.dart';
import 'package:kalaah_mobile/features/home/models/product_model.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

final featuredProductsProvider = FutureProvider<List<Product>>((ref) async {
  return ref.read(homeRepositoryProvider).getFeaturedProducts();
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.read(homeRepositoryProvider).getCategories();
});

final brandsProvider = FutureProvider<List<Brand>>((ref) async {
  return ref.read(homeRepositoryProvider).getBrands();
});

class HomeBanner {
  final String imageUrl;
  final String? title;
  final String? actionRoute;

  const HomeBanner({
    required this.imageUrl,
    this.title,
    this.actionRoute,
  });
}

final homeBannersProvider = Provider<List<HomeBanner>>((ref) {
  return const [
    HomeBanner(
      imageUrl: 'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?w=800',
      title: 'New Collection',
    ),
    HomeBanner(
      imageUrl: 'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=800',
      title: 'Streetwear',
    ),
    HomeBanner(
      imageUrl: 'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=800',
      title: 'Accessories',
    ),
  ];
});
