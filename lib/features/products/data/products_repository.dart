import 'package:kalaah_mobile/core/constants/api_constants.dart';
import 'package:kalaah_mobile/core/network/api_client.dart';
import 'package:kalaah_mobile/features/home/models/product_model.dart';

class ProductsRepository {
  final ApiClient _apiClient;

  ProductsRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<({List<Product> products, int totalPages, int currentPage, int total})>
      getProducts({
    String? category,
    double? minPrice,
    double? maxPrice,
    String? size,
    String? brand,
    String? sort,
    String? search,
    List<String>? ids,
    int page = 1,
    int limit = 20,
  }) async {
    final queryParams = <String, dynamic>{};
    if (category != null) queryParams['category'] = category;
    if (minPrice != null) queryParams['minPrice'] = minPrice;
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice;
    if (size != null) queryParams['size'] = size;
    if (brand != null) queryParams['brand'] = brand;
    if (sort != null) queryParams['sort'] = sort;
    if (search != null) queryParams['search'] = search;
    if (ids != null && ids.isNotEmpty) queryParams['ids'] = ids.join(',');
    queryParams['page'] = page;
    queryParams['limit'] = limit;

    final response =
        await _apiClient.get(ApiConstants.products, queryParameters: queryParams);
    final data = response.data as Map<String, dynamic>;

    final productsList = (data['products'] as List?) ?? (data['data'] as List?) ?? [];
    final products = productsList
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();

    return (
      products: products,
      totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
      currentPage: (data['currentPage'] as num?)?.toInt() ?? 1,
      total: (data['total'] as num?)?.toInt() ?? products.length,
    );
  }

  Future<Product> getProductBySlug(String slug) async {
    final response =
        await _apiClient.get('${ApiConstants.products}/slug/$slug');
    final data = response.data as Map<String, dynamic>;
    final productData = data['product'] as Map<String, dynamic>? ?? data;
    return Product.fromJson(productData);
  }
}
