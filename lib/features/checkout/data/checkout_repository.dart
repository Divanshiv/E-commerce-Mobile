import 'package:kalaah_mobile/core/constants/api_constants.dart';
import 'package:kalaah_mobile/core/network/api_client.dart';
import 'package:kalaah_mobile/features/auth/models/user_model.dart';

class CheckoutRepository {
  final ApiClient _apiClient;

  CheckoutRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<({String orderId, int amount, String currency})> createRazorpayOrder({
    required double amount,
  }) async {
    final response = await _apiClient.post(
      '/payments/razorpay/order',
      data: {'amount': (amount * 100).toInt()},
    );
    final data = response.data as Map<String, dynamic>;
    final orderData = data['order'] as Map<String, dynamic>? ?? data;
    return (
      orderId: orderData['id'] as String,
      amount: (orderData['amount'] as num).toInt(),
      currency: orderData['currency'] as String? ?? 'INR',
    );
  }

  Future<bool> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    final response = await _apiClient.post(
      '/payments/razorpay/verify',
      data: {
        'razorpay_order_id': orderId,
        'razorpay_payment_id': paymentId,
        'razorpay_signature': signature,
      },
    );
    return response.statusCode == 200;
  }

  Future<Map<String, dynamic>> placeOrder({
    required Address address,
    required String paymentMethod,
    String? razorpayPaymentId,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.orders,
      data: {
        'address': address.toJson(),
        'payment': {
          'method': paymentMethod,
          if (razorpayPaymentId != null)
            'razorpayPaymentId': razorpayPaymentId,
        },
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<List<Address>> getAddresses() async {
    final response = await _apiClient.get(ApiConstants.userAddresses);
    final data = response.data as Map<String, dynamic>;
    final addressesList = data['addresses'] as List? ?? data['address'] as List? ?? [];
    return addressesList
        .map((e) => Address.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Address> addAddress(Address address) async {
    final response = await _apiClient.post(
      ApiConstants.userAddresses,
      data: address.toJson(),
    );
    final data = response.data as Map<String, dynamic>;
    final addressData = data['address'] as Map<String, dynamic>? ?? data;
    return Address.fromJson(addressData);
  }

  Future<Map<String, dynamic>> getShipmentConfig() async {
    try {
      final response = await _apiClient.get('/admin/shipment');
      return response.data as Map<String, dynamic>;
    } catch (_) {
      return {'freeShippingThreshold': 999, 'standardRate': 49, 'codCharges': 30};
    }
  }
}
