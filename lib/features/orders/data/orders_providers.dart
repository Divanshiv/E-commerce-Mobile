import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/features/orders/data/orders_repository.dart';
import 'package:kalaah_mobile/features/orders/models/order_model.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  return OrdersRepository();
});

final ordersProvider = FutureProvider<List<Order>>((ref) async {
  return ref.read(ordersRepositoryProvider).getOrders();
});

final orderDetailProvider =
    FutureProvider.family<Order, String>((ref, String id) async {
  return ref.read(ordersRepositoryProvider).getOrderById(id);
});
