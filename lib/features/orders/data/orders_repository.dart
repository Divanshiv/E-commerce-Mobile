import 'package:kalaah_mobile/core/constants/api_constants.dart';
import 'package:kalaah_mobile/core/network/api_client.dart';
import 'package:kalaah_mobile/features/orders/models/order_model.dart';

class OrdersRepository {
  final ApiClient _apiClient;

  OrdersRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<List<Order>> getOrders() async {
    final response = await _apiClient.get(ApiConstants.orders);
    final data = response.data as Map<String, dynamic>;
    final ordersList = data['orders'] as List? ?? data['data'] as List? ?? [];
    return ordersList
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Order> getOrderById(String id) async {
    final response = await _apiClient.get('${ApiConstants.orders}/$id');
    final data = response.data as Map<String, dynamic>;
    final orderData = data['order'] as Map<String, dynamic>? ?? data;
    return Order.fromJson(orderData);
  }
}
