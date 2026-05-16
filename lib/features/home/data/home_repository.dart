import 'package:kalaah_mobile/core/constants/api_constants.dart';
import 'package:kalaah_mobile/core/network/api_client.dart';
import 'package:kalaah_mobile/features/home/models/brand_model.dart';
import 'package:kalaah_mobile/features/home/models/category_model.dart';
import 'package:kalaah_mobile/features/home/models/product_model.dart';

class HomeRepository {
  final ApiClient _apiClient;

  HomeRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<Product>> getFeaturedProducts() async {
    final response = await _apiClient.get(ApiConstants.featuredProducts);
    final data = response.data;
    final List<dynamic> productsList;
    if (data is Map && data['products'] is List) {
      productsList = data['products'];
    } else if (data is List) {
      productsList = data;
    } else {
      productsList = [];
    }
    return productsList
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> getCategories() async {
    final response = await _apiClient.get(ApiConstants.categories);
    final data = response.data;
    final List<dynamic> categoriesList;
    if (data is Map && data['categories'] is List) {
      categoriesList = data['categories'];
    } else if (data is List) {
      categoriesList = data;
    } else {
      categoriesList = [];
    }
    return categoriesList
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Brand>> getBrands() async {
    final response = await _apiClient.get(ApiConstants.brands);
    final data = response.data;
    final List<dynamic> brandsList;
    if (data is Map && data['brands'] is List) {
      brandsList = data['brands'];
    } else if (data is List) {
      brandsList = data;
    } else {
      brandsList = [];
    }
    return brandsList
        .map((e) => Brand.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
