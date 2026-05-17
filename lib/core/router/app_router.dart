import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kalaah_mobile/core/widgets/main_shell.dart';
import 'package:kalaah_mobile/features/auth/presentation/login_screen.dart';
import 'package:kalaah_mobile/features/auth/presentation/signup_screen.dart';
import 'package:kalaah_mobile/features/cart/presentation/cart_screen.dart';
import 'package:kalaah_mobile/features/checkout/presentation/checkout_screen.dart';
import 'package:kalaah_mobile/features/home/presentation/home_screen.dart';
import 'package:kalaah_mobile/features/orders/presentation/order_detail_screen.dart';
import 'package:kalaah_mobile/features/orders/presentation/orders_screen.dart';
import 'package:kalaah_mobile/features/products/presentation/product_detail_screen.dart';
import 'package:kalaah_mobile/features/products/presentation/products_screen.dart';
import 'package:kalaah_mobile/features/profile/presentation/profile_screen.dart';
import 'package:kalaah_mobile/features/wishlist/presentation/wishlist_screen.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shell');

  static GoRouter router() {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/',
      routes: [
        // Shell route wraps main tabs with bottom navigation
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/products',
              builder: (context, state) => const ProductsScreen(),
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
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
        // Routes outside shell (no bottom nav)
        GoRoute(
          path: '/login',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/signup',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/product/:slug',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => ProductDetailScreen(
            slug: state.pathParameters['slug']!,
          ),
        ),
        GoRoute(
          path: '/checkout',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const CheckoutScreen(),
        ),
        GoRoute(
          path: '/orders',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => const OrdersScreen(),
        ),
        GoRoute(
          path: '/orders/:orderId',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) => OrderDetailScreen(
            orderId: state.pathParameters['orderId']!,
          ),
        ),
      ],
    );
  }
}
