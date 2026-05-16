import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/core/theme/app_colors.dart';
import 'package:kalaah_mobile/core/utils/formatters.dart';
import 'package:kalaah_mobile/features/orders/data/orders_providers.dart';
import 'package:kalaah_mobile/shared/widgets/error_display.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Order Detail')),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorDisplay(
          message: error.toString().replaceFirst('ApiException: ', ''),
          onRetry: () => ref.invalidate(orderDetailProvider(orderId)),
        ),
        data: (order) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order number & status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.orderNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  _StatusBadge(status: order.status),
                ],
              ),
              if (order.createdAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Placed on ${Formatters.date(order.createdAt!)}',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              const SizedBox(height: 20),

              // Status Timeline
              _OrderTimeline(status: order.status),
              const SizedBox(height: 20),
              const Divider(),

              // Items
              Text(
                'Items (${order.items.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.image_outlined,
                              color: AppColors.textLight),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              Text('Size: ${item.size} x ${item.quantity}',
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                        Text(
                          Formatters.price(item.totalPrice),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )),
              const Divider(),
              const SizedBox(height: 8),

              // Price Breakdown
              Text(
                'Payment Details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              _PriceRow('Subtotal', Formatters.price(order.subtotal)),
              if (order.discount > 0)
                _PriceRow('Discount', '-${Formatters.price(order.discount)}',
                    color: AppColors.success),
              if (order.shippingCharges > 0)
                _PriceRow('Shipping', Formatters.price(order.shippingCharges)),
              const Divider(height: 16),
              _PriceRow('Total', Formatters.price(order.total), isBold: true),
              const SizedBox(height: 16),

              // Payment Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment: ${order.payment.method.toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${order.payment.status}',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    if (order.payment.razorpayPaymentId != null)
                      Text(
                        'Transaction ID: ${order.payment.razorpayPaymentId}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Delivery Address
              Text(
                'Delivery Address',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(order.address.fullAddress),
              if (order.address.phone != null)
                Text('Phone: ${order.address.phone}'),
              if (order.trackingNumber != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Tracking: ${order.trackingNumber}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  Color _color() {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'confirmed':
        return AppColors.info;
      case 'processing':
        return Colors.purple;
      case 'shipped':
        return AppColors.info;
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        Formatters.orderStatus(status),
        style: TextStyle(
          color: _color(),
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _OrderTimeline extends StatelessWidget {
  final String status;

  const _OrderTimeline({required this.status});

  int _currentStep() {
    const steps = [
      'pending',
      'confirmed',
      'processing',
      'shipped',
      'delivered'
    ];
    final idx = steps.indexOf(status);
    return idx >= 0 ? idx : 0;
  }

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Pending',
      'Confirmed',
      'Processing',
      'Shipped',
      'Delivered'
    ];
    final current = _currentStep();
    final isCancelled = status == 'cancelled';

    return Column(
      children: List.generate(steps.length, (index) {
        final isActive = index <= current && !isCancelled;
        final isLast = index == steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? (index == current
                            ? AppColors.accent
                            : AppColors.success)
                        : AppColors.border,
                  ),
                  child: Icon(
                    index < current || (isActive && !isLast)
                        ? Icons.check
                        : isActive && index == current
                            ? Icons.circle
                            : Icons.circle_outlined,
                    size: 14,
                    color: isActive ? Colors.white : AppColors.textLight,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 30,
                    color: isActive
                        ? (index < current
                            ? AppColors.success
                            : AppColors.accent)
                        : AppColors.border,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
              child: Text(
                steps[index],
                style: TextStyle(
                  fontWeight:
                      isActive && index == current ? FontWeight.bold : FontWeight.normal,
                  color: isActive ? AppColors.textPrimary : AppColors.textLight,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  const _PriceRow(this.label, this.value,
      {this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: isBold ? 16 : 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}


