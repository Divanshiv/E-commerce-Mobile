import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:kalaah_mobile/core/theme/app_colors.dart';
import 'package:kalaah_mobile/core/utils/formatters.dart';
import 'package:kalaah_mobile/core/utils/validators.dart';
import 'package:kalaah_mobile/features/auth/data/auth_providers.dart';
import 'package:kalaah_mobile/features/auth/models/user_model.dart';
import 'package:kalaah_mobile/features/cart/data/cart_providers.dart';
import 'package:kalaah_mobile/features/checkout/data/checkout_providers.dart';
import 'package:kalaah_mobile/shared/widgets/error_display.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressFormKey = GlobalKey<FormState>();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _showAddAddress = false;
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _addAddress() async {
    if (!_addressFormKey.currentState!.validate()) return;
    try {
      final address = Address(
        street: _streetCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        pincode: _pincodeCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
      );
      final added = await ref.read(checkoutRepositoryProvider).addAddress(address);
      ref.invalidate(addressesProvider);
      ref.read(selectedAddressProvider.notifier).state = added;
      setState(() {
        _showAddAddress = false;
        _streetCtrl.clear();
        _cityCtrl.clear();
        _stateCtrl.clear();
        _pincodeCtrl.clear();
        _phoneCtrl.clear();
      });
      Fluttertoast.showToast(msg: 'Address added');
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to add address',
        backgroundColor: AppColors.error,
        textColor: Colors.white,
      );
    }
  }

  Future<void> _placeOrder() async {
    final address = ref.read(selectedAddressProvider);
    if (address == null) {
      Fluttertoast.showToast(msg: 'Please select a delivery address');
      return;
    }

    setState(() => _isPlacingOrder = true);
    try {
      final paymentMethod = ref.read(selectedPaymentMethodProvider);
      final repo = ref.read(checkoutRepositoryProvider);

      if (paymentMethod == 'razorpay') {
        // Get cart total
        final cart = ref.read(cartProvider).valueOrNull;
        if (cart == null) {
          Fluttertoast.showToast(msg: 'Cart is empty');
          return;
        }

        // Create Razorpay order
          await repo.createRazorpayOrder(amount: cart.total);
          // In production, open Razorpay checkout here
        // For now, simulate payment success
        Fluttertoast.showToast(msg: 'Payment successful (simulated)');

        final result = await repo.placeOrder(
          address: address,
          paymentMethod: paymentMethod,
          razorpayPaymentId: 'sim_pay_${DateTime.now().millisecondsSinceEpoch}',
        );

        final orderData = result['order'] as Map<String, dynamic>? ?? result;
        final orderId = orderData['_id']?.toString() ?? '';
        ref.read(cartProvider.notifier).clearCart();
        if (context.mounted) {
          context.go('/orders/$orderId');
        }
      } else {
        // COD
        final result = await repo.placeOrder(
          address: address,
          paymentMethod: 'cod',
        );
        final orderData = result['order'] as Map<String, dynamic>? ?? result;
        final orderId = orderData['_id']?.toString() ?? '';
        ref.read(cartProvider.notifier).clearCart();
        if (context.mounted) {
          context.go('/orders/$orderId');
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Order failed: ${e.toString().replaceFirst('ApiException: ', '')}',
        backgroundColor: AppColors.error,
        textColor: Colors.white,
      );
    } finally {
      setState(() => _isPlacingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressesAsync = ref.watch(addressesProvider);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final paymentMethod = ref.watch(selectedPaymentMethodProvider);
    final cartAsync = ref.watch(cartProvider);
    final user = ref.watch(currentUserProvider);

    final cart = cartAsync.valueOrNull;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 64, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('Please login to checkout'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.push('/login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delivery Address
            Text('Delivery Address',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    )),
            const SizedBox(height: 8),
            addressesAsync.when(
              data: (addresses) {
                if (addresses.isEmpty && !_showAddAddress) {
                  return _buildAddAddressButton();
                }
                return Column(
                  children: [
                    ...addresses.map((addr) => _AddressCard(
                          address: addr,
                          isSelected: selectedAddress?.id == addr.id,
                          onTap: () => ref
                              .read(selectedAddressProvider.notifier)
                              .state = addr,
                        )),
                    if (_showAddAddress) _buildAddressForm(),
                    if (!_showAddAddress) _buildAddAddressButton(),
                  ],
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => ErrorDisplay(
                message: 'Could not load addresses',
                onRetry: () => ref.invalidate(addressesProvider),
              ),
            ),
            const SizedBox(height: 20),

            // Order Summary
            Text('Order Summary',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    )),
            const SizedBox(height: 8),
            if (cart != null)
              ...cart.items.map((item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: Text(item.product.name,
                        style: const TextStyle(fontSize: 14)),
                    subtitle: Text('${item.size} x ${item.quantity}'),
                    trailing: Text(Formatters.price(item.totalPrice)),
                  )),
            const Divider(),
            _SummaryLine('Subtotal', Formatters.price(cart?.subtotal ?? 0)),
            if ((cart?.discount ?? 0) > 0)
              _SummaryLine('Discount',
                  '-${Formatters.price(cart?.discount ?? 0)}',
                  color: AppColors.success),
            _SummaryLine('Total', Formatters.price(cart?.total ?? 0),
                isBold: true),
            const SizedBox(height: 20),

            // Payment Method
            Text('Payment Method',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    )),
            const SizedBox(height: 8),
            _PaymentMethodCard(
              icon: Icons.payments_outlined,
              title: 'Razorpay (UPI, Card, NetBanking)',
              isSelected: paymentMethod == 'razorpay',
              onTap: () => ref
                  .read(selectedPaymentMethodProvider.notifier)
                  .state = 'razorpay',
            ),
            _PaymentMethodCard(
              icon: Icons.money_outlined,
              title: 'Cash on Delivery',
              subtitle: '\u20B9 30 extra charges apply',
              isSelected: paymentMethod == 'cod',
              onTap: () => ref
                  .read(selectedPaymentMethodProvider.notifier)
                  .state = 'cod',
            ),
            const SizedBox(height: 24),

            // Place Order button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed:
                    _isPlacingOrder || selectedAddress == null ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: _isPlacingOrder
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        'Place Order - ${Formatters.price(cart?.total ?? 0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16),
                      ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressForm() {
    return Form(
      key: _addressFormKey,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            TextFormField(
              controller: _streetCtrl,
              decoration: const InputDecoration(
                  labelText: 'Street / Area', isDense: true),
              validator: (v) => Validators.nonEmpty(v, 'Street'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityCtrl,
                    decoration:
                        const InputDecoration(labelText: 'City', isDense: true),
                    validator: (v) => Validators.nonEmpty(v, 'City'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _stateCtrl,
                    decoration:
                        const InputDecoration(labelText: 'State', isDense: true),
                    validator: (v) => Validators.nonEmpty(v, 'State'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _pincodeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Pincode', isDense: true),
                    validator: Validators.pincode,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Phone', isDense: true),
                    validator: Validators.phone,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        setState(() => _showAddAddress = false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _addAddress,
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddAddressButton() {
    return OutlinedButton.icon(
      onPressed: () => setState(() => _showAddAddress = true),
      icon: const Icon(Icons.add),
      label: const Text('Add New Address'),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address address;
  final bool isSelected;
  final VoidCallback onTap;

  const _AddressCard({
    required this.address,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.accent : AppColors.border,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        leading: Icon(
          isSelected ? Icons.check_circle : Icons.location_on_outlined,
          color: isSelected ? AppColors.accent : AppColors.textSecondary,
        ),
        title: Text(address.fullAddress, style: const TextStyle(fontSize: 13)),
        subtitle: address.phone != null ? Text(address.phone!) : null,
        trailing: address.isDefault
            ? Text('Default',
                style: TextStyle(
                    fontSize: 11, color: AppColors.textSecondary))
            : null,
        onTap: onTap,
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodCard({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.accent : AppColors.border,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        leading: Icon(icon,
            color: isSelected ? AppColors.accent : AppColors.textSecondary),
        title: Text(title, style: const TextStyle(fontSize: 14)),
        subtitle:
            subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 12)) : null,
        trailing: Icon(
          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: isSelected ? AppColors.accent : AppColors.textLight,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  const _SummaryLine(this.label, this.value,
      {this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                  color: color)),
        ],
      ),
    );
  }
}
