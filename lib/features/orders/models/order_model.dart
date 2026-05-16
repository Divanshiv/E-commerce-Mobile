class OrderItem {
  final String? productId;
  final String name;
  final String image;
  final String size;
  final int quantity;
  final double price;

  OrderItem({
    this.productId,
    required this.name,
    required this.image,
    required this.size,
    required this.quantity,
    required this.price,
  });

  double get totalPrice => price * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final productData = json['product'];
    String productId;
    String name;
    String image;
    if (productData is Map<String, dynamic>) {
      productId = productData['_id']?.toString() ?? '';
      name = json['name'] ?? productData['name'] ?? '';
      image = json['image'] ?? '';
    } else {
      productId = productData?.toString() ?? '';
      name = json['name'] ?? '';
      image = json['image'] ?? '';
    }

    return OrderItem(
      productId: productId,
      name: name,
      image: image,
      size: json['size'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}

class PaymentInfo {
  final String method;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String status;

  PaymentInfo({
    required this.method,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.status = 'pending',
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    return PaymentInfo(
      method: json['method'] ?? 'cod',
      razorpayOrderId: json['razorpayOrderId'],
      razorpayPaymentId: json['razorpayPaymentId'],
      status: json['status'] ?? 'pending',
    );
  }
}

class OrderAddress {
  final String street;
  final String city;
  final String state;
  final String pincode;
  final String? phone;

  OrderAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
    this.phone,
  });

  String get fullAddress => '$street, $city, $state - $pincode';

  factory OrderAddress.fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      phone: json['phone'],
    );
  }
}

class Order {
  final String id;
  final String orderNumber;
  final String? userId;
  final List<OrderItem> items;
  final double subtotal;
  final double discount;
  final double shippingCharges;
  final double total;
  final String? couponApplied;
  final PaymentInfo payment;
  final OrderAddress address;
  final String status;
  final String? trackingNumber;
  final String? createdAt;

  Order({
    required this.id,
    required this.orderNumber,
    this.userId,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.shippingCharges = 0,
    required this.total,
    this.couponApplied,
    required this.payment,
    required this.address,
    required this.status,
    this.trackingNumber,
    this.createdAt,
  });

  bool get isDelivered => status == 'delivered';
  bool get isCancelled => status == 'cancelled';
  bool get isPending => status == 'pending';

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'];
    List<OrderItem> items = [];
    if (itemsList is List) {
      items = itemsList
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return Order(
      id: json['_id']?.toString() ?? '',
      orderNumber: json['orderNumber'] ?? '',
      userId: json['user']?.toString(),
      items: items,
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      shippingCharges: (json['shippingCharges'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      couponApplied: json['couponApplied'],
      payment: PaymentInfo.fromJson(json['payment'] ?? {}),
      address: OrderAddress.fromJson(json['address'] ?? {}),
      status: json['status'] ?? 'pending',
      trackingNumber: json['trackingNumber'],
      createdAt: json['createdAt'],
    );
  }
}
