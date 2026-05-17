import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kalaah_mobile/features/auth/data/auth_repository.dart';
import 'package:kalaah_mobile/features/auth/data/auth_state.dart';
import 'package:kalaah_mobile/features/auth/models/user_model.dart';
import 'package:kalaah_mobile/features/cart/data/cart_providers.dart';
import 'package:kalaah_mobile/features/cart/data/cart_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.read(authRepositoryProvider),
    ref.read(cartRepositoryProvider),
  );
});

final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  if (authState is Authenticated) {
    return authState.user;
  }
  return null;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final CartRepository _cartRepository;

  AuthNotifier(this._authRepository, this._cartRepository)
      : super(const AuthInitial()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final token = await _authRepository.getToken();
    if (token != null) {
      final user = await _authRepository.getSavedUser();
      if (user != null) {
        state = Authenticated(user);
        return;
      }
    }
    state = const Unauthenticated();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();
    try {
      final result = await _authRepository.login(email: email, password: password);
      // Merge guest cart into server cart after successful login
      await _cartRepository.migrateGuestCart();
      state = Authenticated(result.user);
    } catch (e) {
      state = AuthError(e.toString().replaceFirst('ApiException: ', ''));
    }
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();
    try {
      final result = await _authRepository.signup(
        name: name,
        email: email,
        password: password,
      );
      // Merge guest cart into server cart after successful signup
      await _cartRepository.migrateGuestCart();
      state = Authenticated(result.user);
    } catch (e) {
      state = AuthError(e.toString().replaceFirst('ApiException: ', ''));
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = const Unauthenticated();
  }

  void clearError() {
    if (state is AuthError) {
      state = const Unauthenticated();
    }
  }
}
