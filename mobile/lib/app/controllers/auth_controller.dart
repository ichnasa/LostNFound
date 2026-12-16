import 'package:get/get.dart';

import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';

/// TODO(Anggota 1): Lengkapi login(), register(), logout(), dan restoreSession()
/// dengan shared_preferences sesuai docs/API_SPEC.md.
class AuthController extends GetxController {
  AuthController({required this.api});

  final ApiService api;

  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final currentUser = Rxn<UserModel>();

  Future<void> restoreSession() async {
    // Mode dev awal: bisa langsung masuk dengan token Seeder jika belum ada login UI.
  }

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

  Future<void> logout() async {
    api.setToken(null);
    currentUser.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed(AppRoutes.login);
  }
}
