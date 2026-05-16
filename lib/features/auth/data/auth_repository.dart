import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kalaah_mobile/core/constants/api_constants.dart';
import 'package:kalaah_mobile/core/constants/app_constants.dart';
import 'package:kalaah_mobile/core/network/api_client.dart';
import 'package:kalaah_mobile/features/auth/models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  AuthRepository({
    ApiClient? apiClient,
    FlutterSecureStorage? storage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _storage = storage ?? const FlutterSecureStorage();

  Future<({User user, String token})> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _saveSession(token, user);
    return (user: user, token: token);
  }

  Future<({User user, String token})> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.signup,
      data: {'name': name, 'email': email, 'password': password},
    );
    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _saveSession(token, user);
    return (user: user, token: token);
  }

  Future<User> getProfile() async {
    final response = await _apiClient.get(ApiConstants.userProfile);
    final data = response.data as Map<String, dynamic>;
    final userData = data['user'] as Map<String, dynamic>? ?? data;
    return User.fromJson(userData);
  }

  Future<void> logout() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.userDataKey);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  Future<User?> getSavedUser() async {
    final userData = await _storage.read(key: AppConstants.userDataKey);
    if (userData == null) return null;
    try {
      return User.fromJson(userData as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveSession(String token, User user) async {
    await _storage.write(key: AppConstants.tokenKey, value: token);
    await _storage.write(key: AppConstants.userDataKey, value: user.toJson() as String);
  }
}
