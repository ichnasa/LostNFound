import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/detail_controller.dart';
import '../controllers/report_form_controller.dart';
import '../models/report_model.dart';
import '../services/api_service.dart';
import '../services/ocr_service.dart';
import '../services/report_service.dart';
import '../services/scanner_service.dart';
import '../views/detail_view.dart';
import '../views/home_view.dart';
import '../views/login_view.dart';
import '../views/register_view.dart';
import '../views/report_form_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final routes = [
    // === ANGGOTA 1: AUTH ===
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(name: AppRoutes.register, page: () => const RegisterView()),

    // === ANGGOTA 2: ML KIT & CREATE REPORT ===
    GetPage(
      name: AppRoutes.reportForm,
      page: () => const ReportFormView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => ReportFormController(
            api: Get.find<ApiService>(),
            scanner: Get.find<ScannerService>(),
            ocr: Get.find<OcrService>(),
          ),
        );
      }),
    ),

    // === ANGGOTA 3: HOME, DETAIL, MATCH & CLAIM ===
    GetPage(name: AppRoutes.home, page: () => const HomeView()),
    GetPage(
      name: AppRoutes.detail,
      page: () => const DetailView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => DetailController(
            initial: Get.arguments as ReportModel,
            service: Get.find<ReportService>(),
            auth: Get.find<AuthController>(),
          ),
        );
      }),
    ),
  ];
}
