import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/features/home/models/product_model.dart';
import 'package:kalaah_mobile/features/products/data/products_repository.dart';

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepository();
});

class ProductListState {
  final List<Product> products;
  final bool isLoading;
  final String? error;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  // Filters
  final String? category;
  final double? minPrice;
  final double? maxPrice;
  final List<String> selectedSizes;
  final String? selectedBrand;
  final String? sortBy;
  final String? searchQuery;

  const ProductListState({
    this.products = const [],
    this.isLoading = false,
    this.error,
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasMore = false,
    this.category,
    this.minPrice,
    this.maxPrice,
    this.selectedSizes = const [],
    this.selectedBrand,
    this.sortBy,
    this.searchQuery,
  });

  ProductListState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    String? category,
    double? minPrice,
    double? maxPrice,
    List<String>? selectedSizes,
    String? selectedBrand,
    String? sortBy,
    String? searchQuery,
    bool clearError = false,
  }) {
    return ProductListState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      category: category ?? this.category,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      selectedSizes: selectedSizes ?? this.selectedSizes,
      selectedBrand: selectedBrand ?? this.selectedBrand,
      sortBy: sortBy ?? this.sortBy,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class ProductListNotifier extends StateNotifier<ProductListState> {
  final ProductsRepository _repository;

  ProductListNotifier(this._repository) : super(const ProductListState());

  Future<void> loadProducts({bool refresh = false}) async {
    if (state.isLoading) return;

    final page = refresh ? 1 : state.currentPage;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await _repository.getProducts(
        category: state.category,
        minPrice: state.minPrice,
        maxPrice: state.maxPrice,
        size: state.selectedSizes.isNotEmpty ? state.selectedSizes.first : null,
        brand: state.selectedBrand,
        sort: state.sortBy,
        search: state.searchQuery,
        page: page,
      );

      state = state.copyWith(
        products: refresh
            ? result.products
            : [...state.products, ...result.products],
        isLoading: false,
        currentPage: result.currentPage,
        totalPages: result.totalPages,
        hasMore: result.currentPage < result.totalPages,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceFirst('ApiException: ', ''),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    state = state.copyWith(currentPage: state.currentPage + 1);
    await loadProducts();
  }

  void setFilters({
    String? category,
    double? minPrice,
    double? maxPrice,
    List<String>? selectedSizes,
    String? selectedBrand,
    String? sortBy,
  }) {
    state = state.copyWith(
      category: category,
      minPrice: minPrice,
      maxPrice: maxPrice,
      selectedSizes: selectedSizes,
      selectedBrand: selectedBrand,
      sortBy: sortBy,
      currentPage: 1,
    );
    loadProducts(refresh: true);
  }

  void search(String query) {
    state = state.copyWith(searchQuery: query.isEmpty ? null : query, currentPage: 1);
    loadProducts(refresh: true);
  }

  void resetFilters() {
    state = const ProductListState();
    loadProducts(refresh: true);
  }
}

final productListProvider =
    StateNotifierProvider<ProductListNotifier, ProductListState>((ref) {
  return ProductListNotifier(ref.read(productsRepositoryProvider));
});

final productDetailProvider =
    FutureProvider.family<Product, String>((ref, String slug) async {
  return ref.read(productsRepositoryProvider).getProductBySlug(slug);
});

final selectedSizeProvider = StateProvider<String?>((ref) => null);

final productQuantityProvider = StateProvider<int>((ref) => 1);
