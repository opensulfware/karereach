import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:karereach/app/core/constants.dart';

class ApiService {
  static final ApiService instance = ApiService._init();
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  ApiService._init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: kApiBaseUrl,
        connectTimeout: kApiTimeout,
        receiveTimeout: kApiTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Add interceptor for auth token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Handle 401 - token expired
          if (error.response?.statusCode == 401) {
            // Try to refresh token
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry original request
              final opts = error.requestOptions;
              final token = await _storage.read(key: 'auth_token');
              opts.headers['Authorization'] = 'Bearer $token';
              try {
                final response = await _dio.fetch(opts);
                return handler.resolve(response);
              } catch (e) {
                return handler.next(error);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  // ==================== Auth Endpoints ====================

  Future<Map<String, dynamic>> login(String phone, String pin) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'phone': phone, 'pin': pin},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await _dio.post('/auth/register', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get('/auth/profile');
    return response.data;
  }

  Future<bool> _refreshToken() async {
    try {
      final response = await _dio.post('/auth/refresh');
      final data = response.data as Map<String, dynamic>;
      final dataMap = data['data'] as Map<String, dynamic>;
      final newToken = dataMap['access_token'] as String;
      await _storage.write(key: 'auth_token', value: newToken);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } finally {
      await _storage.delete(key: 'auth_token');
    }
  }

  // ==================== Consultation Endpoints ====================

  Future<Map<String, dynamic>> createConsultation(
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post('/consultations', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getConsultations({
    int page = 1,
    int perPage = 15,
  }) async {
    final response = await _dio.get(
      '/consultations',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getConsultation(String id) async {
    final response = await _dio.get('/consultations/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> uploadImages(
    String consultationId,
    List<String> imagePaths,
  ) async {
    final formData = FormData();
    for (final path in imagePaths) {
      formData.files.add(
        MapEntry('images[]', await MultipartFile.fromFile(path)),
      );
    }

    final response = await _dio.post(
      '/consultations/$consultationId/images',
      data: formData,
      options: Options(headers: {'Content-Type': 'multipart/form-data'}),
    );
    return response.data;
  }

  // ==================== AI Analysis Endpoints ====================

  Future<Map<String, dynamic>> analyzeConsultation(
    String consultationId,
  ) async {
    final response = await _dio.post('/consultations/$consultationId/analyse');
    return response.data;
  }

  Future<Map<String, dynamic>> getAIResult(String consultationId) async {
    final response = await _dio.get('/consultations/$consultationId/result');
    return response.data;
  }

  // ==================== Offline Sync ====================

  Future<Map<String, dynamic>> syncOfflineConsultations(
    List<Map<String, dynamic>> consultations,
  ) async {
    final response = await _dio.post(
      '/consultations/sync',
      data: {'consultations': consultations},
    );
    return response.data;
  }
}
