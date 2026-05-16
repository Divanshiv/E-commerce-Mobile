import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kalaah_mobile/features/auth/presentation/login_screen.dart';
import 'package:kalaah_mobile/features/auth/presentation/signup_screen.dart';
import 'package:kalaah_mobile/features/cart/presentation/cart_screen.dart';
import 'package:kalaah_mobile/features/checkout/presentation/checkout_screen.dart';
import 'package:kalaah_mobile/features/home/presentation/home_screen.dart';
import 'package:kalaah_mobile/features/orders/presentation/order_detail_screen.dart';
import 'package:kalaah_mobile/features/orders/presentation/orders_screen.dart';
import 'package:kalaah_mobile/features/products/presentation/product_detail_screen.dart';
import 'package:kalaah_mobile/features/products/presentation/products_screen.dart';
import 'package:kalaah_mobile/features/wishlist/presentation/wishlist_screen.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static GoRouter router({required bool isAuthenticated}) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/products',
          builder: (context, state) => const ProductsScreen(),
        ),
        GoRoute(
          path: '/product/:slug',
          builder: (context, state) => ProductDetailScreen(
            slug: state.pathParameters['slug']!,
          ),
        ),
        GoRoute(
          path: '/cart',
          builder: (context, state) => const CartScreen(),
        ),
        GoRoute(
          path: '/wishlist',
          builder: (context, state) => const WishlistScreen(),
        ),
        GoRoute(
          path: '/checkout',
          builder: (context, state) => const CheckoutScreen(),
        ),
        GoRoute(
          path: '/orders',
          builder: (context, state) => const OrdersScreen(),
        ),
        GoRoute(
          path: '/orders/:orderId',
          builder: (context, state) => OrderDetailScreen(
            orderId: state.pathParameters['orderId']!,
          ),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const ProductsScreen(),
        ),
      ],
    );
  }
}
