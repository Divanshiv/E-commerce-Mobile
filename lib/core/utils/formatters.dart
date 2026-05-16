import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String price(double amount) {
    final format = NumberFormat.currency(
      symbol: '\u20B9',
      decimalDigits: 0,
      locale: 'en_IN',
    );
    return format.format(amount);
  }

  static String discountPercent(double original, double sale) {
    if (original <= 0) return '';
    final percent = ((original - sale) / original * 100).round();
    return '$percent% OFF';
  }

  static String date(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return isoDate;
    }
  }

  static String orderStatus(String status) {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'processing':
        return 'Processing';
      case 'shipped':
        return 'Shipped';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }
}
