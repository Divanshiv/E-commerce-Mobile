import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/features/auth/models/user_model.dart';
import 'package:kalaah_mobile/features/checkout/data/checkout_repository.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  return CheckoutRepository();
});

final addressesProvider = FutureProvider<List<Address>>((ref) async {
  return ref.read(checkoutRepositoryProvider).getAddresses();
});

final selectedAddressProvider = StateProvider<Address?>((ref) => null);

final selectedPaymentMethodProvider =
    StateProvider<String>((ref) => 'razorpay');

final shipmentConfigProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.read(checkoutRepositoryProvider).getShipmentConfig();
});
