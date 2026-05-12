import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:karereach/app/data/services/api_service.dart';

/// Auth state model
class AuthState {
  final bool isAuthenticated;
  final String? userName;
  final String? userPhone;
  final String? userRegion;
  final String? healthProgramId;
  final DateTime? lastActivity;

  const AuthState({
    this.isAuthenticated = false,
    this.userName,
    this.userPhone,
    this.userRegion,
    this.healthProgramId,
    this.lastActivity,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? userName,
    String? userPhone,
    String? userRegion,
    String? healthProgramId,
    DateTime? lastActivity,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      userRegion: userRegion ?? this.userRegion,
      healthProgramId: healthProgramId ?? this.healthProgramId,
      lastActivity: lastActivity ?? this.lastActivity,
    );
  }
}

/// Auth provider with real API integration
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _checkExistingSession();
  }

  final _api = ApiService.instance;
  final _storage = const FlutterSecureStorage();

  // Storage keys
  static const _keyToken = 'auth_token';
  static const _keyLastActivity = 'last_activity';

  /// Check for existing session on app start
  Future<void> _checkExistingSession() async {
    final token = await _storage.read(key: _keyToken);
    if (token == null) return;

    final lastActivityStr = await _storage.read(key: _keyLastActivity);
    if (lastActivityStr != null) {
      final lastActivity = DateTime.parse(lastActivityStr);
      final now = DateTime.now();
      final difference = now.difference(lastActivity);

      // Auto-logout after 8 hours of inactivity
      if (difference.inHours >= 8) {
        await logout();
        return;
      }
    }

    // Try to fetch profile from API
    try {
      final response = await _api.getProfile();
      final data = response['data'] as Map<String, dynamic>;

      state = AuthState(
        isAuthenticated: true,
        userName: data['name'] as String?,
        userPhone: data['phone'] as String?,
        userRegion: data['region'] as String?,
        healthProgramId: data['health_program_id'] as String?,
        lastActivity: DateTime.now(),
      );
    } catch (e) {
      // Token invalid, clear it
      await logout();
    }
  }

  /// Login with phone and PIN
  Future<String?> login(String phone, String pin) async {
    try {
      final response = await _api.login(phone, pin);
      final data = response['data'] as Map<String, dynamic>;
      final token = data['access_token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      // Store token
      await _storage.write(key: _keyToken, value: token);
      await _storage.write(
        key: _keyLastActivity,
        value: DateTime.now().toIso8601String(),
      );

      state = AuthState(
        isAuthenticated: true,
        userName: user['name'] as String?,
        userPhone: user['phone'] as String?,
        userRegion: user['region'] as String?,
        healthProgramId: user['health_program_id'] as String?,
        lastActivity: DateTime.now(),
      );

      return null; // null = success
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown) {
        return 'Cannot reach server. Make sure the backend is running.';
      }
      if (e.response?.statusCode == 401 || e.response?.statusCode == 422) {
        return 'Invalid phone number or PIN.';
      }
      if (e.response?.statusCode == 403) {
        return 'Account is deactivated. Contact your supervisor.';
      }
      return 'Login failed. Please try again.';
    } catch (e) {
      return 'An unexpected error occurred.';
    }
  }

  /// Register new CHW
  Future<bool> register({
    required String name,
    required String phone,
    required String region,
    required String programId,
    required String pin,
  }) async {
    try {
      final response = await _api.register({
        'name': name,
        'phone': phone,
        'pin': pin,
        'region': region,
        'health_program_id': programId,
      });

      final data = response['data'] as Map<String, dynamic>;
      final token = data['access_token'] as String;
      final user = data['user'] as Map<String, dynamic>;

      // Store token
      await _storage.write(key: _keyToken, value: token);
      await _storage.write(
        key: _keyLastActivity,
        value: DateTime.now().toIso8601String(),
      );

      state = AuthState(
        isAuthenticated: true,
        userName: user['name'] as String?,
        userPhone: user['phone'] as String?,
        userRegion: user['region'] as String?,
        healthProgramId: user['health_program_id'] as String?,
        lastActivity: DateTime.now(),
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Logout and clear session
  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (e) {
      // Ignore errors on logout
    } finally {
      await _storage.deleteAll();
      state = const AuthState();
    }
  }

  /// Update last activity timestamp
  Future<void> updateActivity() async {
    if (!state.isAuthenticated) return;

    final now = DateTime.now();
    await _storage.write(key: _keyLastActivity, value: now.toIso8601String());

    state = state.copyWith(lastActivity: now);
  }
}

/// Auth provider instance
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
