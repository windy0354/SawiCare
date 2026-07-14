// ignore_for_file: prefer_initializing_formals

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthApiClient {
  AuthApiClient({
    Dio? dio,
    FlutterSecureStorage? storage,
    Future<void> Function()? onUnauthorized,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _onUnauthorized = onUnauthorized,
       _dio = dio ?? Dio(BaseOptions(baseUrl: 'https://example.com')) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _storage.delete(key: 'access_token');
            await _storage.delete(key: 'is_guest');
            if (_onUnauthorized != null) {
              await _onUnauthorized();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final FlutterSecureStorage _storage;
  final Future<void> Function()? _onUnauthorized;

  Future<String> exchangeGoogleToken({required String googleToken}) async {
    final response = await _dio.post(
      '/auth/google',
      data: {'google_token': googleToken},
    );
    return (response.data['access_token'] as String?) ?? '';
  }
}
