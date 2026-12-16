import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/report_form_controller.dart';

/// TODO(Anggota 2): Bangun UI scan ML Kit + ScanPreview + form auto-fill + submit.
class ReportFormView extends GetView<ReportFormController> {
  const ReportFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Laporan (ML Kit)')),
      body: const Center(
        child: Text('TODO(Anggota 2): Form Laporan + ML Kit OCR'),
      ),
    );
  }
}
