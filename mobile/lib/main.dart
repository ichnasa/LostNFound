import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/bindings/app_binding.dart';
import 'app/controllers/auth_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/services/api_service.dart';
import 'app/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final api = Get.put<ApiService>(ApiService(), permanent: true);
  final auth = Get.put<AuthController>(AuthController(api: api), permanent: true);
  await auth.restoreSession();

  runApp(
    LostAndFoundApp(
      initialRoute: auth.isLoggedIn.value ? AppRoutes.home : AppRoutes.login,
    ),
  );
}

class LostAndFoundApp extends StatelessWidget {
  const LostAndFoundApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'LostNFound',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AppBinding(),
      initialRoute: initialRoute,
      getPages: AppPages.routes,
    );
  }
}
