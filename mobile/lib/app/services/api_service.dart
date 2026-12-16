import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/env.dart';
import 'api_exception.dart';

class ApiService {
  ApiService({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;
  String? _token;

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: true,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
      );
    }
    return dio;
  }

  void setToken(String? token) {
    _token = token;
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  String? get token => _token;

  String _normalizePath(String path) => path.startsWith('/') ? path : '/$path';

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) =>
      _request(() => _dio.get(_normalizePath(path), queryParameters: queryParameters));

  Future<Map<String, dynamic>> post(String path, {dynamic data}) =>
      _request(() => _dio.post(_normalizePath(path), data: data));

  Future<Map<String, dynamic>> put(String path, {dynamic data}) =>
      _request(() => _dio.put(_normalizePath(path), data: data));

  Future<Map<String, dynamic>> delete(String path) =>
      _request(() => _dio.delete(_normalizePath(path)));

  Future<Map<String, dynamic>> _request(
    Future<Response<dynamic>> Function() call,
  ) async {
    try {
      final response = await call();
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        throw ApiException('Format respons server tidak dikenali.');
      }
      return body;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on TypeError {
      throw ApiException('Struktur data server tidak sesuai dengan model.');
    }
  }
}
