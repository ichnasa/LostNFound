import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;

    // Ambil pesan dari response backend jika tersedia.
    if (data is Map<String, dynamic>) {
      final serverMessage = data['message'];
      final fieldErrors = data['errors'];
      String? firstDetail;

      if (fieldErrors is Map && fieldErrors.isNotEmpty) {
        final firstValue = fieldErrors.values.first;
        if (firstValue is String && firstValue.trim().isNotEmpty) {
          firstDetail = firstValue.trim();
        }
      }

      if (serverMessage is String && serverMessage.isNotEmpty) {
        final message = firstDetail != null && !serverMessage.contains(firstDetail)
            ? '$serverMessage $firstDetail'
            : serverMessage;
        return ApiException(message, statusCode: code);
      }
      if (firstDetail != null) {
        return ApiException(firstDetail, statusCode: code);
      }
    }

    // Pemetaan berdasarkan status HTTP.
    switch (code) {
      case 400:
        return ApiException('Permintaan tidak valid.', statusCode: code);
      case 401:
        return ApiException(
          'Email atau password salah. Silakan login kembali.',
          statusCode: code,
        );
      case 403:
        return ApiException('Kamu tidak memiliki akses.', statusCode: code);
      case 404:
        return ApiException(
          'Data atau alamat yang diminta tidak ditemukan.',
          statusCode: code,
        );
      case 409:
        return ApiException('Data sudah terdaftar.', statusCode: code);
      case 422:
        return ApiException(
          'Data yang dimasukkan tidak valid.',
          statusCode: code,
        );
    }

    // Pemetaan error server.
    if (code != null && code >= 500) {
      return ApiException(
        'Terjadi gangguan pada server. Silakan coba lagi.',
        statusCode: code,
      );
    }

    // Pemetaan berdasarkan tipe DioException.
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException('Koneksi ke server timeout.');

      case DioExceptionType.sendTimeout:
        return ApiException('Pengiriman data terlalu lama.');

      case DioExceptionType.receiveTimeout:
        return ApiException('Server terlalu lama memberikan respons.');

      case DioExceptionType.badCertificate:
        return ApiException('Sertifikat keamanan server tidak valid.');

      case DioExceptionType.transformTimeout:
        return ApiException('Proses pengolahan respons server terlalu lama.');

      case DioExceptionType.connectionError:
        return ApiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet.',
        );

      case DioExceptionType.cancel:
        return ApiException('Permintaan dibatalkan.');

      case DioExceptionType.badResponse:
        return ApiException(
          'Server memberikan respons yang tidak valid.',
          statusCode: code,
        );

      case DioExceptionType.unknown:
        return ApiException('Terjadi kesalahan yang tidak diketahui.');
    }
  }

  @override
  String toString() => message;
}
