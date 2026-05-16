import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

class KalaahApp extends StatelessWidget {
  final bool isAuthenticated;

  const KalaahApp({super.key, this.isAuthenticated = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kalaah Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router(isAuthenticated: isAuthenticated),
    );
  }
}
