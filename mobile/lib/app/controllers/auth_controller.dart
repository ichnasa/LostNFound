import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/api_exception.dart';

class AuthController extends GetxController {
  AuthController({required this.api});

  final ApiService api;

  static const String _tokenKey = 'auth_token';

  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final currentUser = Rxn<UserModel>();

  /// Memulihkan sesi login ketika aplikasi dibuka.

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);

    if (token == null || token.isEmpty) {
      return;
    }

    api.setToken(token);

    try {
      final response = await api.get('/auth/me');

      final data = response['data'] as Map<String, dynamic>;
      final userData = data['user'] as Map<String, dynamic>;

      currentUser.value = UserModel.fromJson(userData);
      isLoggedIn.value = true;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await _clearSession();
      }
      // Error selain 401: pertahankan token.
    } catch (_) {
      // Gangguan tak terduga: pertahankan token.
    }
  }

  /// Login pengguna.
  Future<void> login({required String email, required String password}) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final response = await api.post(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      );

      await _saveSession(response);

      Get.offAllNamed(AppRoutes.home);
    } on ApiException catch (e) {
      Get.snackbar('Login gagal', e.message);
    } catch (_) {
      Get.snackbar('Login gagal', 'Terjadi kesalahan yang tidak diketahui.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Registrasi pengguna baru.
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? nim,
    String? phone,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final response = await api.post(
        '/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'nim': nim?.trim(),
          'phone': phone?.trim(),
        },
      );

      await _saveSession(response);

      Get.offAllNamed(AppRoutes.home);
    } on ApiException catch (e) {
      Get.snackbar('Registrasi gagal', e.message);
    } catch (_) {
      Get.snackbar(
        'Registrasi gagal',
        'Terjadi kesalahan yang tidak diketahui.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Menyimpan token dan data pengguna setelah login/register.
  Future<void> _saveSession(Map<String, dynamic> response) async {
    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final userData = data['user'] as Map<String, dynamic>;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);

    api.setToken(token);
    currentUser.value = UserModel.fromJson(userData);
    isLoggedIn.value = true;
  }

  /// Menghapus sesi lokal.
  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);

    api.setToken(null);
    currentUser.value = null;
    isLoggedIn.value = false;
  }

  /// Mode pengembangan menggunakan akun DevSeeder.
  void enterDevMode() {
    api.setToken('dev-token-mahasiswa');

    currentUser.value = const UserModel(
      id: 1,
      nim: '2311016210001',
      name: 'Budi Dev',
      email: 'dev@ulm.ac.id',
    );

    isLoggedIn.value = true;
    Get.offAllNamed(AppRoutes.home);
  }

  /// Logout pengguna.
  Future<void> logout() async {
    await _clearSession();
    Get.offAllNamed(AppRoutes.login);
  }
}
