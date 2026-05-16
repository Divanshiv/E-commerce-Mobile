class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://10.0.2.2:5001/api';
  static const String baseUrlIOS = 'http://localhost:5001/api';
  static const Duration timeout = Duration(seconds: 30);

  // Auth
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';

  // Products
  static const String products = '/products';
  static const String featuredProducts = '/products/featured';
  static const String categories = '/products/categories';
  static const String brands = '/brands';

  // Cart
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static const String applyCoupon = '/cart/apply-coupon';
  static const String removeCoupon = '/cart/coupon';

  // Wishlist
  static const String wishlist = '/wishlist';

  // Orders
  static const String orders = '/orders';

  // User
  static const String userProfile = '/user/profile';
  static const String userAddresses = '/user/addresses';
}
