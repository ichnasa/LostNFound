import 'package:get/get.dart';

import '../services/api_service.dart';
import '../services/ocr_service.dart';
import '../services/scanner_service.dart';

/// TODO(Anggota 2): Lengkapi alur scan -> OCR -> OcrParser -> auto-fill -> POST /reports.
class ReportFormController extends GetxController {
  ReportFormController({
    required this.api,
    required this.scanner,
    required this.ocr,
  });

  final ApiService api;
  final ScannerService scanner;
  final OcrService ocr;
}
