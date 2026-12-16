import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../services/api_service.dart';
import '../services/ocr_service.dart';
import '../services/report_service.dart';
import '../services/scanner_service.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    final api = Get.put<ApiService>(ApiService(), permanent: true);

    // Anggota 1: Auth
    Get.put<AuthController>(AuthController(api: api), permanent: true);

    // Anggota 2: ML Kit (ganti Fake -> MlKit saat fitur siap)
    Get.put<ScannerService>(FakeScannerService(), permanent: true);
    Get.put<OcrService>(FakeOcrService(), permanent: true);

    // Anggota 3: Home, detail, match, dan claim terhubung ke REST API.
    Get.put<ReportService>(HttpReportService(api: api), permanent: true);
  }
}
