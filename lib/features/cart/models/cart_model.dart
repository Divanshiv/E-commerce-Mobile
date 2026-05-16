import 'package:kalaah_mobile/features/home/models/product_model.dart';

class CartItem {
  final String? id;
  final Product product;
  int quantity;
  final String size;
  final double price;

  CartItem({
    this.id,
    required this.product,
    required this.quantity,
    required this.size,
    required this.price,
  });

  double get totalPrice => price * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productData = json['product'];
    Product product;
    if (productData is Map<String, dynamic>) {
      product = Product.fromJson(productData);
    } else {
      product = Product(
        id: productData?.toString() ?? '',
        name: json['name'] ?? '',
        slug: '',
        description: '',
        price: 0,
        salePrice: 0,
        images: [],
        category: '',
        sizes: [],
      );
    }

    return CartItem(
      id: json['_id']?.toString(),
      product: product,
      quantity: json['quantity'] ?? 1,
      size: json['size'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'product': product.id,
        'quantity': quantity,
        'size': size,
        'price': price,
      };
}

class AppliedCoupon {
  final String code;
  final String discountType;
  final double discountValue;
  final double discountAmount;

  AppliedCoupon({
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.discountAmount,
  });

  factory AppliedCoupon.fromJson(Map<String, dynamic> json) {
    return AppliedCoupon(
      code: json['code'] ?? '',
      discountType: json['discountType'] ?? 'percentage',
      discountValue: (json['discountValue'] ?? 0).toDouble(),
      discountAmount: (json['discountAmount'] ?? 0).toDouble(),
    );
  }
}

class Cart {
  final String? id;
  final String? userId;
  final List<CartItem> items;
  final AppliedCoupon? coupon;

  Cart({
    this.id,
    this.userId,
    this.items = const [],
    this.coupon,
  });

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  double get discount => coupon?.discountAmount ?? 0;

  double get total => subtotal - discount;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory Cart.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'];
    List<CartItem> items = [];
    if (itemsList is List) {
      items =
          itemsList.map((e) => CartItem.fromJson(e as Map<String, dynamic>)).toList();
    }

    AppliedCoupon? coupon;
    final couponData = json['couponApplied'];
    if (couponData is Map<String, dynamic> && couponData.isNotEmpty) {
      coupon = AppliedCoupon.fromJson(couponData);
    }

    return Cart(
      id: json['_id']?.toString(),
      userId: json['userId']?.toString(),
      items: items,
      coupon: coupon,
    );
  }
}
