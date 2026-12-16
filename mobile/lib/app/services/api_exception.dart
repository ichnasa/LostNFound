import 'package:dio/dio.dart';

/// TODO(Anggota 1): Lengkapi pemetaan pesan error untuk seluruh DioExceptionType
/// dan kode HTTP (400, 401, 403, 404, 5xx) sesuai materi Pertemuan 11.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException e) {
    final code = e.response?.statusCode;
    return ApiException(
      e.message ?? 'Gagal menghubungi server.',
      statusCode: code,
    );
  }

  @override
  String toString() => message;
}
