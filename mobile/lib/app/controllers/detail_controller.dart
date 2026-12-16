import 'package:get/get.dart';

import '../models/report_model.dart';
import '../services/report_service.dart';
import 'auth_controller.dart';

/// TODO(Anggota 3): Lengkapi loadMatches(), submitClaim(), verifyClaim(), updateStatus(), deleteReport().
class DetailController extends GetxController {
  DetailController({
    required ReportModel initial,
    required this.service,
    required this.auth,
  }) : report = initial.obs;

  final ReportService service;
  final AuthController auth;
  final Rx<ReportModel> report;
}
