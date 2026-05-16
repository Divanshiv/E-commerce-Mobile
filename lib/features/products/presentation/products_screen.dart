import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kalaah_mobile/core/theme/app_colors.dart';
import 'package:kalaah_mobile/features/products/data/products_providers.dart';
import 'package:kalaah_mobile/shared/widgets/error_display.dart';
import 'package:kalaah_mobile/shared/widgets/loading_widget.dart';
import 'package:kalaah_mobile/shared/widgets/product_card.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _showSearch = false;

  // Filter bottom sheet state
  final _minPriceController = TextEditingController();
  final _maxPriceController = TextEditingController();
  String? _tempCategory;
  String? _tempBrand;
  String? _tempSort;
  List<String> _tempSizes = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Read initial category from route params
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uri = GoRouterState.of(context).uri;
      final category = uri.queryParameters['category'];
      final search = uri.queryParameters['search'];
      final brand = uri.queryParameters['brand'];

      if (category != null || search != null || brand != null) {
        ref.read(productListProvider.notifier).setFilters(
              category: category,
              selectedBrand: brand,
            );
        if (search != null) {
          ref.read(productListProvider.notifier).search(search);
        }
      } else {
        ref.read(productListProvider.notifier).loadProducts(refresh: true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(productListProvider.notifier).loadMore();
    }
  }

  void _showFilters() {
    final state = ref.read(productListProvider);
    _tempCategory = state.category;
    _tempBrand = state.selectedBrand;
    _tempSort = state.sortBy;
    _tempSizes = List.from(state.selectedSizes);
    _minPriceController.text = state.minPrice?.toStringAsFixed(0) ?? '';
    _maxPriceController.text = state.maxPrice?.toStringAsFixed(0) ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => _FilterSheet(
        minPriceController: _minPriceController,
        maxPriceController: _maxPriceController,
        selectedCategory: _tempCategory,
        selectedBrand: _tempBrand,
        selectedSort: _tempSort,
        selectedSizes: _tempSizes,
        onCategoryChanged: (v) => _tempCategory = v,
        onBrandChanged: (v) => _tempBrand = v,
        onSortChanged: (v) => _tempSort = v,
        onSizesChanged: (v) => _tempSizes = v,
        onApply: () {
          ref.read(productListProvider.notifier).setFilters(
                category: _tempCategory,
                minPrice: double.tryParse(_minPriceController.text),
                maxPrice: double.tryParse(_maxPriceController.text),
                selectedSizes: _tempSizes.isEmpty ? null : _tempSizes,
                selectedBrand: _tempBrand,
                sortBy: _tempSort,
              );
          Navigator.pop(ctx);
        },
        onReset: () {
          ref.read(productListProvider.notifier).resetFilters();
          Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productListProvider);

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search products...',
                  border: InputBorder.none,
                ),
                onSubmitted: (query) {
                  ref.read(productListProvider.notifier).search(query);
                  setState(() => _showSearch = false);
                },
              )
            : const Text('Products'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: state.category != null ||
                      state.selectedBrand != null ||
                      state.selectedSizes.isNotEmpty
                  ? AppColors.accent
                  : null,
            ),
            onPressed: _showFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.category != null ||
              state.selectedBrand != null ||
              state.selectedSizes.isNotEmpty)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  if (state.category != null)
                    Chip(
                      label: Text(state.category!, style: const TextStyle(fontSize: 12)),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () {
                        ref.read(productListProvider.notifier).setFilters(category: null);
                      },
                    ),
                  if (state.selectedBrand != null) ...[
                    const SizedBox(width: 4),
                    Chip(
                      label: Text(state.selectedBrand!, style: const TextStyle(fontSize: 12)),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () {
                        ref.read(productListProvider.notifier).setFilters(selectedBrand: null);
                      },
                    ),
                  ],
                  const Spacer(),
                  TextButton(
                    onPressed: () =>
                        ref.read(productListProvider.notifier).resetFilters(),
                    child: const Text('Clear All', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          Expanded(
            child: state.isLoading && state.products.isEmpty
                ? const GridShimmer()
                : state.error != null && state.products.isEmpty
                    ? ErrorDisplay(
                        message: state.error!,
                        onRetry: () => ref
                            .read(productListProvider.notifier)
                            .loadProducts(refresh: true),
                      )
                    : state.products.isEmpty
                        ? const EmptyState(
                            icon: Icons.search_off,
                            title: 'No products found',
                            subtitle: 'Try adjusting your filters or search',
                          )
                        : RefreshIndicator(
                            onRefresh: () => ref
                                .read(productListProvider.notifier)
                                .loadProducts(refresh: true),
                            child: GridView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.68,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: state.products.length +
                                  (state.isLoading ? 2 : 0),
                              itemBuilder: (context, index) {
                                if (index >= state.products.length) {
                                  return const ProductCardShimmer();
                                }
                                final product = state.products[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () =>
                                      context.push('/product/${product.slug}'),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

// Filter Bottom Sheet
class _FilterSheet extends StatelessWidget {
  final TextEditingController minPriceController;
  final TextEditingController maxPriceController;
  final String? selectedCategory;
  final String? selectedBrand;
  final String? selectedSort;
  final List<String> selectedSizes;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onBrandChanged;
  final ValueChanged<String?> onSortChanged;
  final ValueChanged<List<String>> onSizesChanged;
  final VoidCallback onApply;
  final VoidCallback onReset;

  const _FilterSheet({
    required this.minPriceController,
    required this.maxPriceController,
    this.selectedCategory,
    this.selectedBrand,
    this.selectedSort,
    required this.selectedSizes,
    required this.onCategoryChanged,
    required this.onBrandChanged,
    required this.onSortChanged,
    required this.onSizesChanged,
    required this.onApply,
    required this.onReset,
  });

  static const categories = [
    'men-tshirts',
    'women-tshirts',
    'hoodies',
    'joggers',
    'accessories',
  ];

  static const sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  static const sorts = [
    'newest',
    'price_low',
    'price_high',
    'popular',
  ];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.85,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: scrollController,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(onPressed: onReset, child: const Text('Reset')),
                ],
              ),
              const SizedBox(height: 16),

              const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: categories.map((cat) {
                  final selected = selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat.replaceAll('-', ' ').toUpperCase()),
                    selected: selected,
                    onSelected: (_) =>
                        onCategoryChanged(selected ? null : cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              const Text('Size', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: sizes.map((size) {
                  final selected = selectedSizes.contains(size);
                  return FilterChip(
                    label: Text(size),
                    selected: selected,
                    onSelected: (val) {
                      final updated = List<String>.from(selectedSizes);
                      if (val) {
                        updated.add(size);
                      } else {
                        updated.remove(size);
                      }
                      onSizesChanged(updated);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              const Text('Price Range', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: minPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Min',
                        prefixText: '\u20B9 ',
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('-'),
                  ),
                  Expanded(
                    child: TextField(
                      controller: maxPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Max',
                        prefixText: '\u20B9 ',
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: sorts.map((sort) {
                  final labels = {
                    'newest': 'Newest',
                    'price_low': 'Price: Low to High',
                    'price_high': 'Price: High to Low',
                    'popular': 'Popular',
                  };
                  final selected = selectedSort == sort;
                  return ChoiceChip(
                    label: Text(labels[sort] ?? sort),
                    selected: selected,
                    onSelected: (_) =>
                        onSortChanged(selected ? null : sort),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: onApply,
                child: const Text('Apply Filters'),
              ),
            ],
          ),
        );
      },
    );
  }
}
